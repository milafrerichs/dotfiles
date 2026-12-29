# macOS-specific settings, sourced from ~/.zshrc

if [ -x /opt/homebrew/bin/brew ]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

if command -v brew >/dev/null 2>&1; then
  export RUBY_CONFIGURE_OPTS="--with-openssl-dir=$(brew --prefix openssl@3)"
fi

export PATH="/usr/local/share/npm/bin:$PATH"
export PATH="/usr/local/opt/coreutils/libexec/gnubin:$PATH"
export PATH="/usr/local/opt/openssl/bin:$PATH"
export PATH="/usr/local/opt/openjdk/bin:$PATH"

# Google Cloud SDK
if [ -f "$HOME/Downloads/google-cloud-sdk/path.zsh.inc" ]; then . "$HOME/Downloads/google-cloud-sdk/path.zsh.inc"; fi
if [ -f "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc" ]; then . "$HOME/Downloads/google-cloud-sdk/completion.zsh.inc"; fi

alias up='brew update && brew upgrade pyenv'
alias icloud='cd ~/Library/Mobile\ Documents/com~apple~CloudDocs'
alias start='vim ~/Library/Mobile\ Documents/com~apple~CloudDocs/checklist.md'
alias ogc='open /Applications/Google\ Chrome.app --args --disable-web-security --user-data-dir'
alias tailscale="/Applications/Tailscale.app/Contents/MacOS/Tailscale"
