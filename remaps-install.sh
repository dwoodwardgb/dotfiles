#!/usr/bin/env bash
# Install keyboard remaps from this repo.
#   macOS: symlink Karabiner-Elements config
#   Linux: copy keyd configs to /etc/keyd and reload keyd (needs sudo)
set -euo pipefail
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

case "$(uname -s)" in
  Darwin)
    src="$DIR/.config/karabiner/karabiner.json"
    dst="$HOME/.config/karabiner/karabiner.json"
    mkdir -p "$(dirname "$dst")"
    if [ "$src" -ef "$dst" ]; then
      echo "karabiner.json already in place"
    else
      [ -e "$dst" ] && [ ! -L "$dst" ] && mv "$dst" "$dst.bak.$(date +%s)"
      ln -sfn "$src" "$dst"
      echo "linked $dst -> $src"
    fi
    ;;
  Linux)
    if ! command -v keyd >/dev/null; then
      echo "keyd is not installed; install it first (package manager or https://github.com/rvaiya/keyd)" >&2
      exit 1
    fi
    sudo install -d /etc/keyd
    sudo install -m 644 "$DIR/.config/keyd/default.conf" "$DIR/.config/keyd/keychron.conf" /etc/keyd/
    sudo systemctl enable --now keyd
    sudo keyd reload
    echo "keyd configs installed and reloaded"
    ;;
  *) echo "unsupported OS: $(uname -s)" >&2; exit 1 ;;
esac
