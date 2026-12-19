#!/usr/bin/env bash
# Richtet einen Mac ein: curl -fsSL https://raw.githubusercontent.com/FlorianPick/mac_setup/main/bootstrap.sh | bash
# Kann beliebig oft laufen. Alles steckt in main(), damit "curl | bash" das Skript erst ganz liest.
set -euo pipefail

main() {
  # Gerätetyp am Modell erkennen (ab Werk fest, anders als der Rechnername)
  local model host
  model="$(system_profiler SPHardwareDataType | awk -F': ' '/Model Name/ {print $2}')"
  case "$model" in
    "MacBook Air") host=macbook_air ;;
    "Mac mini")    host=mac_mini ;;
    *) echo "Unbekanntes Modell \"$model\", bitte in bootstrap.sh eintragen." >&2; exit 1 ;;
  esac
  echo "==> $model erkannt, richte $host ein"

  # 1. Homebrew (bringt die Xcode Command Line Tools mit)
  command -v brew >/dev/null || /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" </dev/tty
  eval "$(/opt/homebrew/bin/brew shellenv)"
  # shellcheck disable=SC2016  # die Zeile soll wörtlich in .zprofile stehen
  local line='eval "$(/opt/homebrew/bin/brew shellenv)"'
  grep -qxF "$line" ~/.zprofile 2>/dev/null || echo "$line" >> ~/.zprofile

  # 2. Ansible, Repo und Collections
  brew install ansible
  local repo=~/projekte/mac_setup
  if [[ -d "$repo/.git" ]]; then
    git -C "$repo" pull --ff-only
  else
    git clone https://github.com/FlorianPick/mac_setup.git "$repo"
  fi
  cd "$repo"
  ansible-galaxy collection install -r requirements.yml

  # 3. Playbook für dieses Modell
  echo "Tipp: Vorher im App Store anmelden, sonst fehlt Bitwarden (später: --tags packages_mas)."
  ansible-playbook site.yml --limit "$host" -K </dev/tty

  # 4. Dotfiles mit chezmoi (kommt über packages); fragt nach, bevor es eigene Änderungen überschreibt
  if [[ -d ~/.local/share/chezmoi ]]; then
    chezmoi update </dev/tty
  else
    chezmoi init --apply FlorianPick/my_dotfiles </dev/tty
  fi
}

main "$@"
