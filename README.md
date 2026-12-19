# mac_setup

Playbook-Repo für meine Macs (MacBook Air M1, Mac mini M2 Pro). Inventar, host_vars und `site.yml`;
die Rollen kommen aus der Collection [florianpick0.ansible_mac](https://github.com/FlorianPick/ansible_mac).

Stand: im Aufbau.

## Frischen Mac einrichten

```bash
curl -fsSL https://raw.githubusercontent.com/FlorianPick/mac_setup/main/bootstrap.sh | bash
```

Das Skript installiert Homebrew (mit den Xcode Command Line Tools) und Ansible, klont dieses Repo nach
`~/projekte/mac_setup`, installiert die Collections, fragt nach der App-Store-Anmeldung, führt `site.yml` für
diesen Mac aus und wendet zum Schluss die Dotfiles mit chezmoi an. Es kann beliebig oft laufen.

Nur einen Teil ausführen, z. B. die Pakete:

```bash
ansible-playbook site.yml --limit macbook_air -K --tags packages
```

## Manuelle Nacharbeiten

- Apple-ID im App Store anmelden (das Skript fragt danach; `mas` kann sich nicht selbst anmelden).
- Später: Festplattenvollzugriff und Bedienungshilfen für Terminal und VS Code freigeben (lässt sich ohne MDM nicht automatisieren).

## Lizenz

MIT, siehe [LICENSE](LICENSE).
