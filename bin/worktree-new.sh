#!/usr/bin/env zsh

# Script to create a git worktree for a new feature branch
# Usage: worktree-new.sh

set -e

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: Not in a git repository"
    exit 1
fi

# Select mode
# Get the current directory (main repo directory)
MAIN_DIR=$(pwd)

# Select mode
echo "Select mode:"
echo "  1) manual"
echo "  2) linear"
MODE=$(printf "manual\nlinear" | fzf --height=5 --reverse --header="Select mode" 2>/dev/null || read "MODE?Enter mode (manual/linear): ")

if [ "$MODE" != "manual" ] && [ "$MODE" != "linear" ]; then
    echo "Invalid mode"
    exit 1
fi

if [ "$MODE" = "linear" ]; then
    # Linear mode: fetch ticket info using linear-ticket.ts
    read "TICKET_ID?Enter Linear ticket identifier (e.g. EQM-123): "
    if [ -z "$TICKET_ID" ]; then
        echo "Error: Ticket identifier is required"
        exit 1
    fi

    echo "Fetching ticket $TICKET_ID from Linear..."
    TICKET_JSON=$(bun run "~/dotfiles/bin/linear-ticket.ts" "$TICKET_ID" json)

    if [ $? -ne 0 ] || [ -z "$TICKET_JSON" ]; then
        echo "Error: Could not fetch ticket $TICKET_ID"
        exit 1
    fi

    BRANCH=$(echo "$TICKET_JSON" | jq -r '.branchName')
    TITLE=$(echo "$TICKET_JSON" | jq -r '.title')
    DESCRIPTION=$(echo "$TICKET_JSON" | jq -r '.description')
    URL=$(echo "$TICKET_JSON" | jq -r '.url')
    IDENTIFIER=$(echo "$TICKET_JSON" | jq -r '.identifier')
    NAME="$IDENTIFIER"

    echo "Ticket: $IDENTIFIER - $TITLE"
    echo "Branch: $BRANCH"
else
    # Manual mode: user provides name and optional ticket
    read "NAME?Enter a name (used for folder): "
    if [ -z "$NAME" ]; then
        echo "Error: Name is required"
        exit 1
    fi

    read "TICKET?Enter a ticket name (optional, press enter to skip): "

    if [ -z "$TICKET" ]; then
        BRANCH="feat/$NAME"
    else
        BRANCH="feat/mila/$TICKET"
    fi

    echo "Branch: $BRANCH"
fi

# Create worktrees directory one level up if it doesn't exist
WORKTREE_BASE="../worktrees"
if [ ! -d "$WORKTREE_BASE" ]; then
    echo "Creating worktrees directory at $WORKTREE_BASE..."
    mkdir -p "$WORKTREE_BASE"
fi

# Worktree path
WORKTREE_PATH="$WORKTREE_BASE/$NAME"

# Check if worktree already exists
if [ -d "$WORKTREE_PATH" ]; then
    echo "Worktree already exists at $WORKTREE_PATH"
    read "CONFIRM?Do you want to remove and recreate it? (y/N) "
    if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
        git worktree remove "$WORKTREE_PATH" --force
    else
        echo "Aborted"
        exit 0
    fi
fi

# Create worktree with new branch
echo "Creating worktree at $WORKTREE_PATH..."
git worktree add -b "$BRANCH" "$WORKTREE_PATH"

# Copy files and folders
echo "Copying files and folders from main directory..."

# Copy .claude folder if it exists
if [ -d "$MAIN_DIR/.claude" ]; then
    echo "Copying .claude folder..."
    cp -r "$MAIN_DIR/.claude" "$WORKTREE_PATH/"
fi

# Copy .avante folder if it exists
if [ -d "$MAIN_DIR/.avante" ]; then
    echo "Copying .avante folder..."
    cp -r "$MAIN_DIR/.avante" "$WORKTREE_PATH/"
fi

# Copy .specify folder if it exists
if [ -d "$MAIN_DIR/.specify" ]; then
    echo "Copying .specify folder..."
    cp -r "$MAIN_DIR/.specify" "$WORKTREE_PATH/"
fi

# Copy Justfile if it exists
if [ -f "$MAIN_DIR/Justfile" ]; then
    echo "Copying Justfile..."
    cp "$MAIN_DIR/Justfile" "$WORKTREE_PATH/"
fi

# Create todo.md for linear tickets
if [ "$MODE" = "linear" ]; then
    echo "Creating todo.md..."
    cat > "$WORKTREE_PATH/todo.md" <<EOF
# $IDENTIFIER: $TITLE

$URL

## Description

$DESCRIPTION
EOF
fi

echo "Worktree created successfully!"
echo "Path: $WORKTREE_PATH"
echo "Branch: $BRANCH"
echo ""
echo "To navigate to the worktree, run:"
echo "  cd $WORKTREE_PATH"
