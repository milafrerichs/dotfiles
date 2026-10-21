#!/usr/bin/env zsh

# Script to select a GitHub PR and create a worktree for it
# Usage: gh-pr-worktree.sh

set -e
echo "Create Worktree for PR"

# Check if gh is installed
if ! command -v gh &> /dev/null; then
    echo "Error: GitHub CLI (gh) is not installed"
    echo "Install it with: brew install gh"
    exit 1
fi

# Check if fzf is installed
if ! command -v fzf &> /dev/null; then
    echo "Error: fzf is not installed"
    echo "Install it with: brew install fzf"
    exit 1
fi

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: Not in a git repository"
    exit 1
fi

# Get the repository from git remote
REPO=$(gh repo view --json nameWithOwner -q .nameWithOwner 2>/dev/null)
if [ -z "$REPO" ]; then
    echo "Error: Could not determine GitHub repository from remote"
    exit 1
fi

echo "Repository: $REPO"
echo "Fetching pull requests..."

# Fetch PRs with number, title, and labels
# Format: "#123  PR Title  [label1, label2]"
PR_LIST=$(gh pr list --repo "$REPO" --limit 100 --json number,title,labels --jq '.[] | "#\(.number)  \(.title)  [\(.labels | map(.name) | join(", "))]"')

if [ -z "$PR_LIST" ]; then
    echo "No open pull requests found"
    exit 0
fi

# Use fzf to select a PR
SELECTED=$(echo "$PR_LIST" | fzf --height=20 --reverse --header="Select a PR to create worktree" --preview="gh pr view {1} --repo $REPO")

if [ -z "$SELECTED" ]; then
    echo "No PR selected"
    exit 0
fi

# Extract PR number from selection
PR_NUMBER=$(echo "$SELECTED" | grep -o '#[0-9]\+' | sed 's/#//')

echo "Selected PR #$PR_NUMBER"

# Get PR branch name
PR_BRANCH=$(gh pr view "$PR_NUMBER" --repo "$REPO" --json headRefName -q .headRefName)

if [ -z "$PR_BRANCH" ]; then
    echo "Error: Could not get branch name for PR #$PR_NUMBER"
    exit 1
fi

echo "Branch: $PR_BRANCH"

# Create worktrees directory if it doesn't exist
WORKTREE_BASE="../worktrees"
mkdir -p "$WORKTREE_BASE"

# Worktree path
WORKTREE_PATH="$WORKTREE_BASE/pr-$PR_NUMBER"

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

# Fetch the PR branch (without checking it out in the main worktree)
echo "Fetching PR branch..."
git fetch origin "pull/$PR_NUMBER/head:$PR_BRANCH" 2>/dev/null || git fetch origin "$PR_BRANCH:$PR_BRANCH"

# Create worktree
echo "Creating worktree at $WORKTREE_PATH..."
git worktree add "$WORKTREE_PATH" "$PR_BRANCH"

# Get the current directory (main repo directory)
MAIN_DIR=$(pwd)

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

# Copy Justfile if it exists
if [ -f "$MAIN_DIR/Justfile" ]; then
    echo "Copying Justfile..."
    cp "$MAIN_DIR/Justfile" "$WORKTREE_PATH/"
fi

# Change to worktree directory and setup
echo "Setting up namespace and running seeds..."
cd "$WORKTREE_PATH"

# Create encore namespace
echo "Creating encore namespace: pr-$PR_NUMBER"
encore ns switch -c "pr-$PR_NUMBER"

# Run seeds
echo "Running seeds..."
npm run db:seed

# Return to original directory
cd "$MAIN_DIR"

echo "✓ Worktree created successfully!"
echo "Path: $WORKTREE_PATH"
echo ""
echo "To navigate to the worktree, run:"
echo "  cd $WORKTREE_PATH"
