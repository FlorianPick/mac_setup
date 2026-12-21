# mac_setup

Playbook-Repo für meine Macs (MacBook Air M1, Mac mini M2 Pro). Inventar, host_vars und `site.yml`;
die Rollen kommen aus der Collection [florianpick0.ansible_mac](https://github.com/FlorianPick/ansible_mac).

Stand: im Aufbau.

## Frischen Mac einrichten

```bash
curl -fsSL https://raw.githubusercontent.com/FlorianPick/mac_setup/main/bootstrap.sh | bash
```

Das Skript installiert Homebrew (mit den Xcode Command Line Tools) und Ansible, klont dieses Repo nach
`~/projekte/mac_setup`, installiert die Collections und führt `site.yml` aus. Es kann beliebig oft laufen.

## Dotfiles

Die Dotfiles aus [my_dotfiles](https://github.com/FlorianPick/my_dotfiles) holt die Rolle `chezmoi` am Ende von
`site.yml`: beim ersten Lauf `chezmoi init`, danach `chezmoi git pull` und `chezmoi apply`, wenn etwas abweicht.
Nur die Dotfiles:

```bash
ansible-playbook site.yml --tags chezmoi
```

Wurde eine Datei lokal geändert, bricht die Rolle ab und nennt sie. Dann von Hand `chezmoi diff` ansehen und
`chezmoi apply` (Fassung aus dem Repo) oder `chezmoi add <datei>` (lokale Fassung ins Repo).

## Gerätetyp

Jeder Mac im Inventar hat einen Typ: `laptop` (MacBook Air) oder `desktop` (Mac mini). `site.yml` erkennt am Akku,
welcher Typ dieser Mac ist, und richtet nur den passenden Eintrag ein. Ein `--limit` braucht es deshalb nicht.
Was nur für einen Typ gilt, steht in `inventory/group_vars/laptop/` bzw. `inventory/group_vars/desktop/`; in Tasks
reicht `when: mac_type == 'laptop'`.

Nur einen Teil ausführen, z. B. die Pakete:

```bash
ansible-playbook site.yml --tags packages
```

## Manuelle Nacharbeiten

- Hintergrundbild: setzt die Rolle `system` für alle Spaces. Nur wenn sie warnt (unbekanntes Format nach einem
  macOS-Update): Systemeinstellungen → Hintergrundbild → „Polarlicht“ auswählen, „Auf allen Spaces anzeigen“ an.
- Mac mini: automatische Anmeldung einschalten (Systemeinstellungen → Benutzer:innen & Gruppen → „Automatisch anmelden
  als“ fp), damit er nach einem Stromausfall ohne Hilfe wieder läuft; die Rolle `server` prüft das nur. Läufe auf dem
  mini in Ghostty mit `-K` (kein Fingerabdrucksensor).
- Später: Festplattenvollzugriff und Bedienungshilfen für Terminal und VS Code freigeben (lässt sich ohne MDM nicht automatisieren).

## Lizenz

MIT, siehe [LICENSE](LICENSE).
