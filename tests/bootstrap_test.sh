#!/usr/bin/env bash
# Tests für die Hilfsfunktionen in bootstrap.sh (ohne Installation).
set -uo pipefail

cd "$(dirname "$0")/.." || exit 1
export BOOTSTRAP_SOURCE_ONLY=1
# shellcheck source=bootstrap.sh
source ./bootstrap.sh
# bootstrap.sh setzt -e; die Tests prüfen Exit-Codes selbst.
set +e

failures=0
assert_eq() {
  local expected="$1" actual="$2" label="$3"
  if [[ "$expected" == "$actual" ]]; then
    echo "ok   - $label"
  else
    echo "FAIL - $label: erwartet '$expected', bekommen '$actual'"
    failures=$((failures + 1))
  fi
}

test_host_mapping() {
  local out rc tty
  assert_eq "macbook_air" "$(map_host MacBook-Air-von-Florian)" "map_host kennt das Air"
  map_host Unbekannt >/dev/null; rc=$?
  assert_eq "1" "$rc" "map_host lehnt unbekannte Namen ab"

  tty="$(mktemp)"; printf 'falsch\nmac_mini\n' > "$tty"
  out="$(BOOTSTRAP_TTY="$tty" ask_host 2>/dev/null)"
  assert_eq "mac_mini" "$out" "ask_host fragt nach ungültiger Eingabe erneut"

  printf 'a\nb\nc\n' > "$tty"
  BOOTSTRAP_TTY="$tty" ask_host >/dev/null 2>&1; rc=$?
  assert_eq "1" "$rc" "ask_host gibt nach drei ungültigen Eingaben auf"
  rm -f "$tty"
}

test_zprofile_idempotent() {
  local f
  f="$(mktemp)"
  ensure_zprofile_line "$f"
  ensure_zprofile_line "$f"
  assert_eq "1" "$(grep -c 'brew shellenv' "$f")" "ensure_zprofile_line schreibt die Zeile nur einmal"
  rm -f "$f"
}

test_host_mapping
test_zprofile_idempotent

if (( failures > 0 )); then
  echo "$failures Test(s) fehlgeschlagen"
  exit 1
fi
echo "Alle Tests bestanden"
