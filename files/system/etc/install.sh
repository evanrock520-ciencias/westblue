#!/usr/bin/env bash
set -euo pipefail

if (( EUID == 0 )); then
  echo "Run this script as your desktop user without sudo." >&2
  exit 1
fi

cd -- "$(dirname -- "${BASH_SOURCE[0]}")"

echo "Installing Homebrew packages..."
if ! command -v brew >/dev/null; then
  export PATH="/home/linuxbrew/.linuxbrew/bin:$PATH"
fi
if ! command -v brew >/dev/null; then
  echo "Homebrew is unavailable. Check the brew-setup service and retry." >&2
  exit 1
fi
brew bundle install --file="$PWD/Brewfile" --no-upgrade

echo "Applying dotfiles..."
source_dir=$(chezmoi source-path)
if [[ ! -e "$source_dir/.git" ]]; then
  chezmoi init --branch chezmoi https://github.com/evanrock520-ciencias/dotfiles.git
fi

chezmoi apply

echo "Setting the desktop icon theme to pixora-dark..."
gsettings set org.gnome.desktop.interface icon-theme pixora-dark
if [[ $(gsettings get org.gnome.desktop.interface icon-theme) != "'pixora-dark'" ]]; then
  echo "Could not save the icon theme. Run this script inside your desktop session." >&2
  exit 1
fi

echo "Creating Distrobox containers..."
distrobox assemble create --file "$PWD/distrobox.ini"

echo "Installation complete. Sign out and back in to load the desktop settings."
