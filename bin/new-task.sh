#!/usr/bin/env zsh

# Script to start working on a new task
# Usage: new-task.sh <name-or-linear-ticket>
# Examples:
#   new-task.sh EQM-123
#   new-task.sh fix-auth-bug

set -e

SCRIPT_DIR="$(dirname "$(realpath "$0")")"

# Check arguments
if [ -z "$1" ]; then
    echo "Usage: new-task.sh <name-or-linear-ticket>"
    echo "Examples:"
    echo "  new-task.sh EQM-123"
    echo "  new-task.sh fix-auth-bug"
    exit 1
fi

TASK_INPUT="$1"

# Check if we're in a git repository
if ! git rev-parse --git-dir > /dev/null 2>&1; then
    echo "Error: Not in a git repository"
    exit 1
fi

# Initialize variables
TICKET_NUMBER=""
BRANCH_NAME=""
TICKET_DESCRIPTION=""
TICKET_TITLE=""

# Determine if input is a Linear ticket (matches pattern like EQM-123, ABC-456)
if [[ "$TASK_INPUT" =~ ^[A-Z]+-[0-9]+$ ]]; then
    TICKET_NUMBER="$TASK_INPUT"
    echo "Linear ticket detected: $TICKET_NUMBER"

    # Check for LINEAR_API_KEY
    if [ -z "$LINEAR_API_KEY" ]; then
        echo "Error: LINEAR_API_KEY environment variable is not set"
        echo "Set it with: export LINEAR_API_KEY=your_api_key"
        exit 1
    fi

    # Check if bun is installed
    if ! command -v bun &> /dev/null; then
        echo "Error: bun is not installed"
        echo "Install it with: curl -fsSL https://bun.sh/install | bash"
        exit 1
    fi

    # Fetch ticket info from Linear
    echo "Fetching ticket info from Linear..."
    TICKET_JSON=$(bun "$SCRIPT_DIR/linear-ticket.ts" "$TICKET_NUMBER" json 2>&1)

    if [ $? -ne 0 ]; then
        echo "Error fetching ticket from Linear:"
        echo "$TICKET_JSON"
        exit 1
    fi

    # Parse JSON response
    BRANCH_NAME=$(echo "$TICKET_JSON" | jq -r '.branchName')
    TICKET_TITLE=$(echo "$TICKET_JSON" | jq -r '.title')
    TICKET_DESCRIPTION=$(echo "$TICKET_JSON" | jq -r '.description')
    TICKET_URL=$(echo "$TICKET_JSON" | jq -r '.url')

    if [ "$BRANCH_NAME" = "null" ] || [ -z "$BRANCH_NAME" ]; then
        # Fallback to lowercase ticket number if no branch name from Linear
        BRANCH_NAME=$(echo "$TASK_INPUT" | tr '[:upper:]' '[:lower:]')
        echo "No branch name from Linear, using: $BRANCH_NAME"
    fi

    echo "Title: $TICKET_TITLE"
    echo "Branch: $BRANCH_NAME"
    echo "URL: $TICKET_URL"
else
    BRANCH_NAME="$TASK_INPUT"
    echo "Task name: $TASK_INPUT"
fi

echo ""
echo "Branch name: $BRANCH_NAME"

# Get main branch
MAIN_BRANCH=$(git symbolic-ref refs/remotes/origin/HEAD 2>/dev/null | sed 's@^refs/remotes/origin/@@' || echo "main")
echo "Main branch: $MAIN_BRANCH"

# Create worktrees directory if it doesn't exist
WORKTREE_BASE="../worktrees"
mkdir -p "$WORKTREE_BASE"

# Worktree path
WORKTREE_PATH="$WORKTREE_BASE/$BRANCH_NAME"

# Check if worktree already exists
if [ -d "$WORKTREE_PATH" ]; then
    echo "Worktree already exists at $WORKTREE_PATH"
    read "CONFIRM?Do you want to remove and recreate it? (y/N) "
    if [[ "$CONFIRM" =~ ^[Yy]$ ]]; then
        git worktree remove "$WORKTREE_PATH" --force
    else
        echo "Opening existing worktree..."
        # Just open tmux session for existing worktree
        ABSOLUTE_PATH=$(cd "$WORKTREE_PATH" && pwd)
        tmuxinator start equimatch --name="$BRANCH_NAME" --root="$ABSOLUTE_PATH"
        exit 0
    fi
fi

# Fetch latest from origin
echo "Fetching latest from origin..."
git fetch origin

# Create worktree from main branch with new branch
echo "Creating worktree at $WORKTREE_PATH..."
git worktree add -b "$BRANCH_NAME" "$WORKTREE_PATH" "origin/$MAIN_BRANCH"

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

# Change to worktree directory and setup
echo "Setting up worktree..."
cd "$WORKTREE_PATH"

# Get absolute path for tmuxinator
ABSOLUTE_PATH=$(pwd)

# Initialize speckit if specify command exists
if command -v specify &> /dev/null; then
    echo "Initializing speckit..."

    if [ -n "$TICKET_DESCRIPTION" ] && [ "$TICKET_DESCRIPTION" != "null" ]; then
        # Create a spec file with the ticket description
        echo "Creating spec from Linear ticket description..."

        # Create .specify directory if it doesn't exist
        mkdir -p ".specify"

        # Create the spec file with ticket info
        SPEC_FILE=".specify/ticket.md"
        cat > "$SPEC_FILE" << EOF
# $TICKET_TITLE

**Ticket:** [$TICKET_NUMBER]($TICKET_URL)

## Description

$TICKET_DESCRIPTION
EOF
        echo "Created spec file: $SPEC_FILE"

        # Initialize speckit with the description
        specify init . --ai claude --description "$TICKET_TITLE: $TICKET_DESCRIPTION" || true
    else
        specify init . --ai claude || true
    fi
fi

# Create encore namespace if encore is available
if command -v encore &> /dev/null; then
    echo "Creating encore namespace: $BRANCH_NAME"
    encore ns switch -c "$BRANCH_NAME" || true

    # Run seeds
    echo "Running seeds..."
    npm run db:seed || true
fi

# Return to original directory
cd "$MAIN_DIR"

echo ""
echo "Worktree created successfully!"
echo "Path: $WORKTREE_PATH"

if [ -n "$TICKET_NUMBER" ]; then
    echo ""
    echo "Linear Ticket: $TICKET_NUMBER"
    echo "Title: $TICKET_TITLE"
    echo "URL: $TICKET_URL"
    echo ""
    echo "The branch name '$BRANCH_NAME' from Linear will auto-link PRs to the ticket."
fi

echo ""
echo "Starting tmux session..."

# Start tmuxinator with custom root path
# The --name flag sets the session name, --root overrides the root directory
tmuxinator start equimatch --name="$BRANCH_NAME" --root="$ABSOLUTE_PATH"
