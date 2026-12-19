#!/usr/bin/env bash
# Richtet einen Mac mit mac_setup ein. Beliebig oft ausführbar.
#
# Frischer Mac:
#   curl -fsSL https://raw.githubusercontent.com/FlorianPick/mac_setup/main/bootstrap.sh | bash
# Vorhandener Checkout:
#   bash ~/projekte/mac_setup/bootstrap.sh
set -euo pipefail

REPO_URL="https://github.com/FlorianPick/mac_setup.git"
REPO_DIR="${HOME}/projekte/mac_setup"
DEV_LINK="${HOME}/projekte/collections/ansible_collections/florianpick0/ansible_mac"
DOTFILES_REPO="FlorianPick/my_dotfiles"
BREW="/opt/homebrew/bin/brew"
# shellcheck disable=SC2016  # Zeile soll wörtlich in ~/.zprofile landen
BREW_SHELLENV_LINE='eval "$(/opt/homebrew/bin/brew shellenv)"'
VALID_HOSTS=(macbook_air mac_mini)

say() { printf '==> %s\n' "$*" >&2; }
die() { printf 'Fehler: %s\n' "$*" >&2; exit 1; }

# Eingaben kommen vom Terminal, auch wenn das Skript per "curl | bash" läuft.
tty_in() { printf '%s' "${BOOTSTRAP_TTY:-/dev/tty}"; }

# LocalHostName -> Inventarname; Exit 1, wenn unbekannt.
map_host() {
  case "$1" in
    MacBook-Air-von-Florian) echo "macbook_air" ;;
    *) return 1 ;;
  esac
}

# Fragt nach dem Inventarnamen, höchstens dreimal.
ask_host() {
  local answer valid attempt
  for attempt in 1 2 3; do
    printf 'Welcher Mac ist das? (%s) ' "${VALID_HOSTS[*]}" >&2
    IFS= read -r answer || return 1
    for valid in "${VALID_HOSTS[@]}"; do
      if [[ "$answer" == "$valid" ]]; then
        echo "$answer"
        return 0
      fi
    done
    printf 'Unbekannt: "%s" (Versuch %s von 3)\n' "$answer" "$attempt" >&2
  done < "$(tty_in)"
  return 1
}

# Hängt die brew-shellenv-Zeile an, wenn sie fehlt.
ensure_zprofile_line() {
  local file="$1"
  touch "$file"
  grep -qxF "$BREW_SHELLENV_LINE" "$file" || printf '%s\n' "$BREW_SHELLENV_LINE" >> "$file"
}

check_system() {
  [[ "$(uname -m)" == "arm64" ]] || die "Nur für Apple Silicon (arm64)."
  grep -qx admin <<< "$(id -Gn | tr ' ' '\n')" || die "Der Benutzer muss Administrator sein."
}

install_homebrew() {
  if [[ ! -x "$BREW" ]]; then
    say "Homebrew installieren (installiert fehlende Xcode Command Line Tools mit)"
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)" < "$(tty_in)"
  fi
  ensure_zprofile_line "${HOME}/.zprofile"
  eval "$("$BREW" shellenv)"
}

install_ansible() {
  brew list ansible >/dev/null 2>&1 || { say "Ansible installieren"; brew install ansible; }
}

update_repo() {
  if [[ -d "${REPO_DIR}/.git" ]]; then
    say "mac_setup aktualisieren"
    git -C "$REPO_DIR" pull --ff-only
  else
    say "mac_setup klonen"
    mkdir -p "$(dirname "$REPO_DIR")"
    git clone "$REPO_URL" "$REPO_DIR"
  fi
}

install_collections() {
  if [[ -e "$DEV_LINK" ]]; then
    say "Entwicklungs-Link gefunden, Collection-Installation übersprungen"
    return
  fi
  say "Collections installieren"
  (cd "$REPO_DIR" && ansible-galaxy collection install -r requirements.yml -p ./collections --force)
}

confirm_app_store() {
  local answer
  printf 'Bist du im App Store angemeldet? [j/n] ' >&2
  IFS= read -r answer < "$(tty_in)"
  if [[ "$answer" != "j" ]]; then
    open -a "App Store"
    printf 'Bitte im App Store anmelden und dann Enter drücken. ' >&2
    IFS= read -r _ < "$(tty_in)"
  fi
}

run_playbook() {
  local host
  host="$(map_host "$(scutil --get LocalHostName)")" || host="$(ask_host)" || die "Kein gültiger Mac gewählt."
  say "Playbook für ${host} ausführen (fragt nach dem sudo-Passwort)"
  (cd "$REPO_DIR" && ansible-playbook site.yml --limit "$host" -K < "$(tty_in)")
}

apply_dotfiles() {
  say "Dotfiles mit chezmoi anwenden"
  chezmoi init --apply "$DOTFILES_REPO" < "$(tty_in)"
}

main() {
  check_system
  install_homebrew
  install_ansible
  update_repo
  install_collections
  confirm_app_store
  run_playbook
  apply_dotfiles
  say "Fertig. Manuelle Nacharbeiten stehen in ${REPO_DIR}/README.md."
}

[[ "${BOOTSTRAP_SOURCE_ONLY:-0}" == 1 ]] || main "$@"
