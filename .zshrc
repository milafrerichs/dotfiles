# Shared zsh config for macOS and Linux.
# OS-specific settings live in ~/dotfiles/zsh/{macos,linux}.zsh,
# machine-specific (unversioned) settings go in ~/.zshrc.local.

DOTFILES="$HOME/dotfiles"

# Path to your oh-my-zsh configuration.
ZSH=$HOME/.oh-my-zsh

# Set name of the theme to load.
# Look in ~/.oh-my-zsh/themes/
# Optionally, if you set this to "random", it'll load a random theme each
# time that oh-my-zsh is loaded.
ZSH_THEME="robbyrussell"

# Set to this to use case-sensitive completion
# CASE_SENSITIVE="true"

# Comment this out to disable bi-weekly auto-update checks
# DISABLE_AUTO_UPDATE="true"

# Uncomment following line if you want red dots to be displayed while waiting for completion
# COMPLETION_WAITING_DOTS="true"

# Which plugins would you like to load? (plugins can be found in ~/.oh-my-zsh/plugins/*)
# Custom plugins may be added to ~/.oh-my-zsh/custom/plugins/
plugins=(git rails ruby bundler heroku)

[ -f "$ZSH/oh-my-zsh.sh" ] && source "$ZSH/oh-my-zsh.sh"

source "$DOTFILES/zsh/aliases"

# Keep agent instructions and skills linked (Claude Code, Codex)
"$DOTFILES/link-agents.sh"

# OS-specific config
case "$OSTYPE" in
  darwin*) source "$DOTFILES/zsh/macos.zsh" ;;
  linux*)  source "$DOTFILES/zsh/linux.zsh" ;;
esac

export EDITOR='vim'
export GOPATH=$HOME/go
export NVM_DIR="$HOME/.nvm"

### Added by the Heroku Toolbelt
export PATH="/usr/local/heroku/bin:$PATH"
export PATH="/usr/local/bin:$PATH"
export PATH="$GOPATH/bin:$PATH"
export PATH="$HOME/.local/bin:$PATH"
export EDITOR='nvim'

export PATH="/usr/local/opt/coreutils/libexec/gnubin:$PATH"

# Added by serverless binary installer
export PATH="$HOME/.serverless/bin:$PATH"
export PATH="$DOTFILES/bin:$PATH"

# Encore
if [ -d "$HOME/.encore" ]; then
  export ENCORE_INSTALL="$HOME/.encore"
  export PATH="$ENCORE_INSTALL/bin:$PATH"
fi

[ -s "$NVM_DIR/nvm.sh" ] && \. "$NVM_DIR/nvm.sh"
[ -s "$NVM_DIR/bash_completion" ] && \. "$NVM_DIR/bash_completion"  # This loads nvm bash_completion

export PATH="${ASDF_DATA_DIR:-$HOME/.asdf}/shims:$PATH"

[ -f "$HOME/.local/bin/env" ] && . "$HOME/.local/bin/env"
[ -f "$HOME/.atuin/bin/env" ] && . "$HOME/.atuin/bin/env"
command -v atuin >/dev/null 2>&1 && eval "$(atuin init zsh)"

# Machine-specific overrides (not in git)
[ -f "$HOME/.zshrc.local" ] && source "$HOME/.zshrc.local"

# bun completions
# [ -s "/Users/milafrerichs/.bun/_bun" ] && source "/Users/milafrerichs/.bun/_bun"

# bun
# export BUN_INSTALL="$HOME/.bun"
# export PATH="$BUN_INSTALL/bin:$PATH"
