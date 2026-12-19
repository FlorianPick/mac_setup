#!/usr/bin/env bash
# site.yml ohne --limit muss sofort abbrechen: beide Hosts laufen lokal, sonst liefe alles doppelt auf diesem Mac.
set -uo pipefail
cd "$(dirname "$0")/.." || exit 1

out="$(ANSIBLE_BECOME_ASK_PASS=False ansible-playbook site.yml --check 2>&1)"; rc=$?
if [[ $rc -ne 0 ]] && grep -q -- '--limit' <<< "$out" && ! grep -qE '(Finder|Homebrew) \|' <<< "$out"; then
  echo "ok   - site.yml ohne --limit bricht vor der Rolle ab"
else
  echo "FAIL - site.yml ohne --limit lief weiter (rc=$rc)"
  exit 1
fi
