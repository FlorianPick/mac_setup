# Test in einer macOS-VM (UTM)

Bevor ein echter Mac eingerichtet wird, läuft `bootstrap.sh` in einer macOS-VM in UTM. Die VM hat keinen Akku und gilt
für `site.yml` deshalb als `desktop`: Sie wird wie der `mac_mini` eingerichtet.

## VM

- UTM-VM `macOS` (Apple Silicon, 64 GB Platte), liegt auf der externen SSD: `/Volumes/External Data/utm_vm/macOS.utm`.
  Die SSD muss beim Testen angeschlossen sein.
- UTM 5.0.9 stürzt unter macOS 27.3 ab, wenn das VM-Fenster im Vollbild aufgeht: UTM-Hauptfenster vorher aus dem
  Vollbild holen (Ctrl+Cmd+F).
- Snapshots: `Basis` (vorbereitet, siehe unten, noch ohne Homebrew), danach je Abnahme ein eigener.

## Basis vorbereiten (einmalig, von Hand in der VM)

1. **Freigabe** (in UTM, VM aus): VM bearbeiten → Freigegebenes Verzeichnis → `~/projekte` des Hosts, schreibgeschützt.
   In der VM erscheint es unter `/Volumes/My Shared Files/projekte`.
2. **Entfernte Anmeldung**: Systemeinstellungen → Allgemein → Freigaben → Entfernte Anmeldung an.
3. **Schlüssel des Hosts** (MacBook Air) erlauben:

   ```bash
   mkdir -p ~/.ssh && chmod 700 ~/.ssh
   echo "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIF9SehtFh2WMMeDkb5rX9yGpNkytm0Tfc1fCKVmvvS3k SSH server macbook_air" >> ~/.ssh/authorized_keys
   chmod 600 ~/.ssh/authorized_keys
   ```

4. **sudo ohne Passwort, nur in dieser Test-VM** (auf echten Macs gilt Touch ID):

   ```bash
   echo "$USER ALL=(ALL) NOPASSWD: ALL" | sudo tee /etc/sudoers.d/vm-test
   sudo chmod 440 /etc/sudoers.d/vm-test
   ```

5. **App Store**: mit der Apple-ID anmelden versuchen (in VMs nicht immer möglich).
6. **IP-Adresse** notieren: `ipconfig getifaddr en0`.
7. VM ausschalten, in UTM Snapshot `Basis` anlegen.

Prüfen vom Host:

```bash
ssh <benutzer>@<ip> 'sw_vers -productVersion; sudo -n true && echo sudo-ok; df -h / | tail -1; ls "/Volumes/My Shared Files"'
```

## Testablauf

1. **Erstlauf wie auf einem neuen Mac** (im Terminal der VM; beim Prompt `BECOME password` nur Enter):

   ```bash
   curl -fsSL https://raw.githubusercontent.com/FlorianPick/mac_setup/main/bootstrap.sh | bash 2>&1 | tee ~/bootstrap.log
   ```

2. **Ungepushte Stände testen**: In der VM auf die Kopie im Freigabeordner zeigen, wie auf dem Host:

   ```bash
   mkdir -p ~/projekte/collections/ansible_collections/florianpick0
   ln -sfn "/Volumes/My Shared Files/projekte/ansible_mac" ~/projekte/collections/ansible_collections/florianpick0/ansible_mac
   cd ~/projekte/mac_setup && ansible-galaxy collection list florianpick0.ansible_mac   # zeigt den Pfad
   ansible-playbook site.yml
   ```

3. **Idempotenz**: Ein zweiter Lauf direkt danach muss `changed=0` und `failed=0` melden.
4. **Zurück auf Anfang**: VM aus, in UTM Snapshot `Basis` wiederherstellen.

## In der VM nicht testbar

- Touch ID für sudo (nur die Datei `/etc/pam.d/sudo_local` lässt sich prüfen).
- App-Store-Apps, wenn die Anmeldung mit der Apple-ID nicht geht.
- SSH-Agent von Bitwarden, solange Bitwarden in der VM nicht angemeldet ist (Rolle `ssh` warnt).
