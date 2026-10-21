# Linux-specific settings, sourced from ~/.zshrc

# Linuxbrew, if installed
if [ -x /home/linuxbrew/.linuxbrew/bin/brew ]; then
  eval "$(/home/linuxbrew/.linuxbrew/bin/brew shellenv)"
fi

# Google Cloud SDK (apt package or manual install in ~)
for gcloud_dir in /usr/share/google-cloud-sdk /usr/lib/google-cloud-sdk "$HOME/google-cloud-sdk"; do
  if [ -f "$gcloud_dir/path.zsh.inc" ]; then
    . "$gcloud_dir/path.zsh.inc"
    [ -f "$gcloud_dir/completion.zsh.inc" ] && . "$gcloud_dir/completion.zsh.inc"
    break
  fi
done
unset gcloud_dir

# User-installed gems (gem install --user-install), for any ruby version
for gem_bin in "$HOME"/.local/share/gem/ruby/*/bin(N/); do
  export PATH="$gem_bin:$PATH"
done
unset gem_bin

alias up='sudo apt-get update && sudo apt-get upgrade'
alias open='xdg-open'
if command -v xclip >/dev/null 2>&1; then
  alias pbcopy='xclip -selection clipboard'
  alias pbpaste='xclip -selection clipboard -o'
fi

# Point docker clients at the rootless podman socket
# (same path as `podman info --format '{{.Host.RemoteSocket.Path}}'`, without the startup cost)
if command -v podman >/dev/null 2>&1 && [ -z "$DOCKER_HOST" ]; then
  export DOCKER_HOST="unix://${XDG_RUNTIME_DIR:-/run/user/$(id -u)}/podman/podman.sock"
fi
