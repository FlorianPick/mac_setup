#!/usr/bin/env bash
# Richtet einen Mac ein: curl -fsSL https://raw.githubusercontent.com/FlorianPick/mac_setup/main/bootstrap.sh | bash
# Kann beliebig oft laufen. Alles steckt in main(), damit "curl | bash" das Skript erst ganz liest.
set -euo pipefail

main() {
  # 1. Homebrew (bringt die Xcode Command Line Tools mit) und Ansible
  command -v brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
  eval "$(/opt/homebrew/bin/brew shellenv)"
  brew install ansible

  # 2. Dieses Repo und die Collections
  local repo=~/projekte/mac_setup
  if [[ -d "$repo/.git" ]]; then
    git -C "$repo" pull --ff-only
  else
    git clone https://github.com/FlorianPick/mac_setup.git "$repo"
  fi
  cd "$repo"
  ansible-galaxy collection install -r requirements.yml

  # 3. Playbook: erkennt selbst, ob dies ein laptop oder desktop ist
  echo "Tipp: Vorher im App Store anmelden, sonst fehlt Bitwarden."
  ansible-playbook site.yml -K </dev/tty

  # 4. Dotfiles mit chezmoi (kommt über packages); fragt nach, bevor es eigene Änderungen überschreibt
  if [[ -d ~/.local/share/chezmoi ]]; then
    chezmoi update </dev/tty
  else
    chezmoi init --apply FlorianPick/my_dotfiles </dev/tty
  fi
}

main "$@"
