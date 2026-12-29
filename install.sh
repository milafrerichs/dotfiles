#!/usr/bin/env bash
# Entry point: installs OS-specific packages, then links the dotfiles.
set -euo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "$(uname -s)" in
  Darwin)
    "$DOTFILES/install-macos.sh"
    ;;
  Linux)
    if command -v apt-get >/dev/null 2>&1; then
      "$DOTFILES/install-ubuntu.sh"
    else
      echo "Unsupported Linux distribution (apt-get not found)" >&2
      exit 1
    fi
    ;;
  *)
    echo "Unsupported OS: $(uname -s)" >&2
    exit 1
    ;;
esac

link_file() {
  local src="$DOTFILES/$1" dest="$2"
  if [ ! -e "$src" ]; then
    echo "skip: $src does not exist"
    return
  fi
  ln -sfn "$src" "$dest"
  echo "linked: $dest -> $src"
}

link_file .vimrc ~/.vimrc
link_file .vimrc.after ~/.vimrc.after
link_file .vimrc.before ~/.vimrc.before
link_file .zshrc ~/.zshrc
link_file .tmux.conf ~/.tmux.conf
link_file .zshrc.history ~/.zshrc.history
link_file .working_man.yml ~/.working_man.yml
link_file tmuxinator.yml ~/tmuxinator.yml
link_file .gitconfig ~/.gitconfig
link_file Justfile ~/justfile
link_file nvim ~/.config/nvim

"$DOTFILES/link-agents.sh"

if [ ! -d "$HOME/.oh-my-zsh" ]; then
  RUNZSH=no KEEP_ZSHRC=yes sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
fi
