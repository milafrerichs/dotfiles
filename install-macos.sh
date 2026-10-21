#!/usr/bin/env bash
set -euo pipefail

# Homebrew (missing on a brand new Mac)
if ! command -v brew >/dev/null 2>&1; then
  NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi
if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

# brew_install <command> [formula]: installs formula unless command already exists
brew_install() {
  local cmd="$1" formula="${2:-$1}"
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "already installed: $cmd"
  else
    brew install "$formula"
  fi
}

brew_install zsh
brew_install tmux
brew_install just
brew_install nvim neovim
brew_install gh
brew_install cmake
brew_install tig

#needed for middleman
gem install bundler
gem install eventmachine -- --with-cppflags=-I"$(brew --prefix openssl)/include"
