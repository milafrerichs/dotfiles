#!/usr/bin/env bun

import { readdirSync, statSync, existsSync, readFileSync } from "fs";
import { execSync } from "child_process";
import { join, basename } from "path";

const DEV_DIR = `${process.env.HOME}/Development`;
const MAX_DEPTH = 3;

interface Worktree {
  name: string;
  path: string;
  remote: string;
  branch: string;
}

interface Row {
  type: "item";
  label: string;
  worktree: Worktree;
  selected: boolean;
}

function runGit(cmd: string, cwd: string): string {
  try {
    return execSync(cmd, { cwd, stdio: ["pipe", "pipe", "pipe"] })
      .toString()
      .trim();
  } catch {
    return "";
  }
}

function findWorktrees(dir: string, depth: number): Worktree[] {
  if (depth <= 0) return [];

  let entries: string[];
  try {
    entries = readdirSync(dir);
  } catch {
    return [];
  }

  const results: Worktree[] = [];

  for (const entry of entries) {
    if (entry.startsWith(".")) continue;
    const fullPath = join(dir, entry);

    let stat;
    try {
      stat = statSync(fullPath);
    } catch {
      continue;
    }

    if (!stat.isDirectory()) continue;

    const gitPath = join(fullPath, ".git");
    if (existsSync(gitPath)) {
      const gitStat = statSync(gitPath);
      if (gitStat.isFile()) {
        // It's a worktree — .git is a file
        const remote = runGit("git remote get-url origin", fullPath) || "no remote";
        const branch = runGit("git branch --show-current", fullPath) || "unknown";
        results.push({
          name: basename(fullPath),
          path: fullPath,
          remote,
          branch,
        });
        continue; // don't recurse into worktrees
      }
      // .git is a directory = main repo, recurse but don't add
    }

    results.push(...findWorktrees(fullPath, depth - 1));
  }

  return results;
}

function shortenPath(p: string): string {
  const home = process.env.HOME || "";
  return p.startsWith(home) ? "~" + p.slice(home.length) : p;
}

function buildRows(worktrees: Worktree[]): Row[] {
  return worktrees.map((wt) => ({
    type: "item",
    label: `${wt.name}  \x1b[2m${shortenPath(wt.path)}\x1b[0m  \x1b[33m${wt.branch}\x1b[0m  \x1b[2m(${wt.remote})\x1b[0m`,
    worktree: wt,
    selected: false,
  }));
}

function renderList(rows: Row[], cursor: number): string {
  const lines: string[] = [
    "\x1b[1mSelect worktrees to clean\x1b[0m  (↑/↓ move, x toggle, enter confirm, q quit)\n",
  ];

  if (rows.length === 0) {
    lines.push("  No worktrees found under ~/Development.");
  }

  for (let i = 0; i < rows.length; i++) {
    const row = rows[i];
    const pointer = i === cursor ? "\x1b[36m❯\x1b[0m" : " ";
    const check = row.selected ? "\x1b[32m✔\x1b[0m" : " ";
    const text = i === cursor ? `\x1b[36m${row.label}\x1b[0m` : row.label;
    lines.push(`  ${pointer} ${check}  ${text}`);
  }

  lines.push("");
  return lines.join("\n");
}

async function interactiveSelect(rows: Row[]): Promise<Worktree[]> {
  if (rows.length === 0) return [];

  let cursor = 0;
  const { stdin, stdout } = process;
  stdin.setRawMode(true);
  stdin.resume();

  function draw() {
    stdout.write("\x1b[2J\x1b[H");
    stdout.write(renderList(rows, cursor));
  }

  draw();

  for await (const chunk of stdin) {
    const key = Buffer.isBuffer(chunk) ? chunk.toString("utf8") : String(chunk);

    if (key === "\x1b[A") {
      if (cursor > 0) cursor--;
      draw();
    } else if (key === "\x1b[B") {
      if (cursor < rows.length - 1) cursor++;
      draw();
    } else if (key === "x") {
      rows[cursor].selected = !rows[cursor].selected;
      draw();
    } else if (key === "\r" || key === "\n") {
      stdin.setRawMode(false);
      stdin.pause();
      stdout.write("\x1b[2J\x1b[H");
      return rows.filter((r) => r.selected).map((r) => r.worktree);
    } else if (key === "\x03" || key === "q") {
      stdin.setRawMode(false);
      stdin.pause();
      stdout.write("\x1b[2J\x1b[H");
      process.exit(0);
    }
  }

  return [];
}

type Action = "delete" | "node_modules";

interface ActionRow {
  label: string;
  value: Action;
}

function renderActionMenu(rows: ActionRow[], cursor: number): string {
  const lines = ["\x1b[1mAction for selected worktrees:\x1b[0m\n"];
  for (let i = 0; i < rows.length; i++) {
    const pointer = i === cursor ? "\x1b[36m❯\x1b[0m" : " ";
    const text = i === cursor ? `\x1b[36m${rows[i].label}\x1b[0m` : rows[i].label;
    lines.push(`  ${pointer}  ${text}`);
  }
  lines.push("");
  return lines.join("\n");
}

async function selectAction(): Promise<Action> {
  const rows: ActionRow[] = [
    { label: "Delete entire directory", value: "delete" },
    { label: "Remove node_modules only", value: "node_modules" },
  ];

  let cursor = 0;
  const { stdin, stdout } = process;
  stdin.setRawMode(true);
  stdin.resume();

  function draw() {
    stdout.write("\x1b[2J\x1b[H");
    stdout.write(renderActionMenu(rows, cursor));
  }

  draw();

  for await (const chunk of stdin) {
    const key = Buffer.isBuffer(chunk) ? chunk.toString("utf8") : String(chunk);

    if (key === "\x1b[A") {
      if (cursor > 0) cursor--;
      draw();
    } else if (key === "\x1b[B") {
      if (cursor < rows.length - 1) cursor++;
      draw();
    } else if (key === "\r" || key === "\n") {
      stdin.setRawMode(false);
      stdin.pause();
      stdout.write("\x1b[2J\x1b[H");
      return rows[cursor].value;
    } else if (key === "\x03" || key === "q") {
      stdin.setRawMode(false);
      stdin.pause();
      stdout.write("\x1b[2J\x1b[H");
      process.exit(0);
    }
  }

  return "node_modules";
}

function removeNodeModules(wtPath: string): void {
  const topLevel = join(wtPath, "node_modules");
  if (existsSync(topLevel)) {
    execSync(`rm -rf "${topLevel}"`);
    console.log(`  ✔ Removed ${shortenPath(topLevel)}`);
  }

  // Check one level deeper for monorepo packages
  let subdirs: string[] = [];
  try {
    subdirs = readdirSync(wtPath).filter((e) => {
      const p = join(wtPath, e);
      try {
        return statSync(p).isDirectory() && !e.startsWith(".");
      } catch {
        return false;
      }
    });
  } catch {
    return;
  }

  for (const sub of subdirs) {
    const nm = join(wtPath, sub, "node_modules");
    if (existsSync(nm)) {
      execSync(`rm -rf "${nm}"`);
      console.log(`  ✔ Removed ${shortenPath(nm)}`);
    }
  }
}

async function main() {
  console.log("Scanning ~/Development for worktrees…");
  const worktrees = findWorktrees(DEV_DIR, MAX_DEPTH);

  if (worktrees.length === 0) {
    console.log("No worktrees found.");
    process.exit(0);
  }

  const rows = buildRows(worktrees);
  const selected = await interactiveSelect(rows);

  if (selected.length === 0) {
    console.log("Nothing selected. Exiting.");
    process.exit(0);
  }

  const action = await selectAction();

  console.log(
    `\n${action === "delete" ? "Deleting" : "Removing node_modules from"} ${selected.length} worktree(s)…\n`
  );

  for (const wt of selected) {
    console.log(`→ ${wt.name}  (${shortenPath(wt.path)})`);
    try {
      if (action === "delete") {
        execSync(`rm -rf "${wt.path}"`);
        console.log(`  ✔ Deleted`);
      } else {
        removeNodeModules(wt.path);
      }
    } catch (err) {
      console.error(`  ✘ Error: ${err}`);
    }
  }

  console.log("\nDone.");
}

main();
