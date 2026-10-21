#!/usr/bin/env bash
set -euo pipefail

sudo apt-get update
sudo apt-get install -y \
  build-essential \
  ca-certificates \
  cmake \
  curl \
  git \
  libssl-dev \
  ruby-full \
  tig \
  unzip \
  wget

# apt_install <command> [package]: installs package unless command already exists
apt_install() {
  local cmd="$1" pkg="${2:-$1}"
  if command -v "$cmd" >/dev/null 2>&1; then
    echo "already installed: $cmd"
  else
    sudo apt-get install -y "$pkg"
  fi
}

apt_install zsh
apt_install tmux
apt_install just

# apt's neovim is usually too old for the lua config, so install the latest release
if command -v nvim >/dev/null 2>&1; then
  echo "already installed: nvim"
else
  case "$(uname -m)" in
    x86_64) NVIM_ARCH=x86_64 ;;
    aarch64 | arm64) NVIM_ARCH=arm64 ;;
    *) echo "Unsupported architecture: $(uname -m)" >&2; exit 1 ;;
  esac
  curl -fsSL -o /tmp/nvim.tar.gz \
    "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${NVIM_ARCH}.tar.gz"
  sudo rm -rf /opt/nvim
  sudo mkdir -p /opt/nvim
  sudo tar -C /opt/nvim --strip-components=1 -xzf /tmp/nvim.tar.gz
  sudo ln -sfn /opt/nvim/bin/nvim /usr/local/bin/nvim
  rm /tmp/nvim.tar.gz
fi

# GitHub CLI from GitHub's official apt repository
if command -v gh >/dev/null 2>&1; then
  echo "already installed: gh"
else
  sudo mkdir -p -m 755 /etc/apt/keyrings
  wget -qO- https://cli.github.com/packages/githubcli-archive-keyring.gpg \
    | sudo tee /etc/apt/keyrings/githubcli-archive-keyring.gpg >/dev/null
  sudo chmod go+r /etc/apt/keyrings/githubcli-archive-keyring.gpg
  echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" \
    | sudo tee /etc/apt/sources.list.d/github-cli.list >/dev/null
  sudo apt-get update
  sudo apt-get install -y gh
fi

if [ "$(basename "${SHELL:-}")" != "zsh" ]; then
  chsh -s "$(command -v zsh)"
fi

#needed for middleman
gem install --user-install bundler
gem install --user-install eventmachine
