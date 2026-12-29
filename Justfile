import '~/dotfiles/just/podcasts/justfile'
import '~/dotfiles/just/uv/justfile'
import '~/dotfiles/just/django/justfile'

default_pattern := "extract_wisdom"

yt video pattern=default_pattern:
	fabric -y "{{video}}" --stream --pattern {{pattern}}


t3add project_title:
	t3 project add --title {{project_title}} .

# Preview dependencies of T3 worktrees idle for 7+ days; add --delete to remove them.
worktree-deps-clean *args:
	~/dotfiles/bin/worktree-deps-clean.py {{args}}

# Link shared agent instructions and skills into Claude Code and Codex.
link-agents:
	~/dotfiles/link-agents.sh
