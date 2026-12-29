#!/usr/bin/env python3
"""Delete installed dependencies and build output from idle T3 worktrees.

Shows what it would delete; pass --delete to do it. The worktree itself, its branch and
uncommitted changes stay. Reinstall with `npm ci` or `uv sync` when you reopen one.

A worktree is idle when its last commit or checkout, its uncommitted files and its Claude
sessions are all older than --days. Worktrees used by a running process are skipped.
"""

import argparse
import os
import shutil
import subprocess
import sys
import time
from pathlib import Path

HOME = Path.home()
WORKTREES = HOME / ".t3/worktrees"
CLAUDE_PROJECTS = HOME / ".claude/projects"
FOLDER_NAMES = {"node_modules", ".venv", ".next", ".build"}
MAX_DEPTH = 4


def git(worktree, *args):
    return subprocess.run(
        ["git", "--no-optional-locks", "-C", worktree, *args],
        capture_output=True, text=True, errors="surrogateescape",
    )


def modified(path):
    try:
        return os.lstat(path).st_mtime
    except OSError:
        return 0


def last_used(worktree):
    """Time of the latest activity, or None when git cannot read the worktree."""
    status = git(worktree, "status", "--porcelain", "-z", "--no-renames", "-uall")
    head_log = git(worktree, "rev-parse", "--path-format=absolute", "--git-path", "logs/HEAD")
    if status.returncode or head_log.returncode:
        return None
    paths = [head_log.stdout.strip()]
    paths += [worktree / entry[3:] for entry in status.stdout.split("\0") if entry]
    sessions = CLAUDE_PROJECTS / str(worktree).replace("/", "-").replace(".", "-")
    paths += sessions.glob("*.jsonl")
    return max(map(modified, paths)) or None


def paths_in_use():
    """Working directories and command lines of every running process."""
    if Path("/proc/self/cwd").exists():
        found = []
        for process in Path("/proc").glob("[0-9]*"):
            for read in (
                lambda: os.readlink(process / "cwd"),
                lambda: (process / "cmdline").read_text(errors="replace"),
            ):
                try:
                    found.append(read())
                except OSError:
                    pass  # ended meanwhile, or another user's process
        return "\n".join(found)
    commands = (["ps", "-axww", "-o", "command="], ["lsof", "-d", "cwd", "-Fn"])
    return "\n".join(subprocess.run(c, capture_output=True, text=True).stdout for c in commands)


def dependency_folders(worktree):
    for folder, children, _ in os.walk(worktree):
        folder = Path(folder)
        matches = [c for c in children if c in FOLDER_NAMES or c.startswith(".venv-")]
        deep = len(folder.relative_to(worktree).parts) >= MAX_DEPTH - 1
        children[:] = [] if deep else [c for c in children if c not in matches and c != ".git"]
        for path in (folder / match for match in matches):
            relative = str(path.relative_to(worktree))
            ignored = git(worktree, "check-ignore", "-q", relative).returncode == 0
            tracked = git(worktree, "ls-files", "--", relative)
            if not path.is_symlink() and ignored and tracked.returncode == 0 and not tracked.stdout:
                yield path


def freed_bytes(folder):
    """Disk space the folder gives back; files hard-linked from elsewhere (uv) free nothing."""
    files = {}
    for parent, _, names in os.walk(folder):
        for name in names:
            try:
                info = os.lstat(os.path.join(parent, name))
            except OSError:
                continue
            seen = files.get(info.st_ino, (0,))[0]
            files[info.st_ino] = (seen + 1, info.st_nlink, info.st_blocks * 512)
    return sum(size for seen, links, size in files.values() if seen >= links)


def positive_days(text):
    days = float(text)
    if not days > 0:
        raise argparse.ArgumentTypeError("must be more than 0")
    return days


def main():
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawTextHelpFormatter)
    parser.add_argument("--delete", action="store_true", help="delete instead of only showing")
    parser.add_argument("--days", type=positive_days, default=7, help="idle days (default: 7)")
    parser.add_argument("--root", type=Path, default=WORKTREES, help=f"default: {WORKTREES}")
    args = parser.parse_args()

    root = args.root.expanduser().resolve()
    in_use = paths_in_use()
    total = count = 0
    failed = False
    for marker in sorted(root.glob("*/*/.git")):
        worktree = marker.parent
        name = worktree.relative_to(root)
        if not marker.is_file():
            continue  # a full clone, not a worktree
        used = last_used(worktree)
        if used is None:
            print(f"skipped, git cannot read it: {name}", file=sys.stderr)
            continue
        idle_days = (time.time() - used) / 86400
        if idle_days < args.days:
            continue
        folders = list(dependency_folders(worktree))
        if not folders:
            continue
        if str(worktree) in in_use:
            print(f"skipped, in use: {name}")
            continue
        size = sum(map(freed_bytes, folders))
        if args.delete:
            for folder in folders:
                try:
                    shutil.rmtree(folder)
                except OSError as error:
                    failed = True
                    print(f"could not delete {folder}: {error}", file=sys.stderr)
        total += size
        count += 1
        labels = ", ".join(str(f.relative_to(worktree)) for f in folders)
        print(f"{size / 1e9:5.1f} GB  idle {idle_days:3.0f} days  {name}  ({labels})")

    verb = "Deleted" if args.delete else "Would delete"
    print(f"{verb} dependencies in {count} worktrees, about {total / 1e9:.1f} GB.")
    if count and not args.delete:
        print("Run again with --delete to do it.")
    return 1 if failed else 0


if __name__ == "__main__":
    sys.exit(main())
