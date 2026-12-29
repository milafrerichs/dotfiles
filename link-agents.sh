#!/usr/bin/env bash
# Links the shared agent instructions and skills into Claude Code and Codex.
# Safe to re-run: prints only what it changes. Runs from install.sh and .zshrc.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SKILLS="$DOTFILES/ai/agents/skills"

# link <src> <dest>: a real file or directory at dest is backed up, never overwritten
link() {
  local src="$1" dest="$2" backup
  [ -L "$dest" ] && [ "$dest" -ef "$src" ] && return
  if [ -e "$dest" ] && [ ! -L "$dest" ]; then
    # Outside the skills directories, so a backup is never loaded as a skill
    backup="$HOME/.agents/backup/$(date +%Y%m%d%H%M%S)$dest"
    mkdir -p "$(dirname "$backup")"
    mv "$dest" "$backup"
    echo "backed up: $dest -> $backup"
  fi
  ln -sfn "$src" "$dest"
  echo "linked: $dest -> $src"
}

mkdir -p ~/.claude/skills ~/.codex ~/.agents/skills

# One source of truth: Claude Code reads CLAUDE.md, Codex reads AGENTS.md
link "$DOTFILES/ai/CLAUDE.md" ~/.claude/CLAUDE.md
link "$DOTFILES/ai/CLAUDE.md" ~/.codex/AGENTS.md

# Claude Code reads ~/.claude/skills, Codex reads ~/.agents/skills. Skills are
# linked one by one because both tools keep their own skills there too.
for dir in ~/.claude/skills ~/.agents/skills; do
  for skill in "$SKILLS"/*/SKILL.md; do
    skill="${skill%/SKILL.md}"
    link "$skill" "$dir/${skill##*/}"
  done

  # Drop links to skills that were renamed or removed from the dotfiles
  for dest in "$dir"/*; do
    if [ -L "$dest" ] && [ ! -e "$dest" ]; then
      case "$(readlink "$dest")" in
        "$SKILLS"/*) rm "$dest"; echo "removed: $dest" ;;
      esac
    fi
  done
done
