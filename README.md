# nixos-config

NixOS 26.11 + Hyprland + Home-Manager für das ThinkPad T450s. Erzeugt aus der Anleitung in `../guide/`.

## Aufbau

```
flake.nix                           Einstiegspunkt, zwei Ausgaben (siehe unten)
hosts/thinkpad-nixos/
  configuration.nix                 Systemkonfiguration (Boot, Benutzer, SDDM, Fonts)
  hardware-configuration.nix        FEHLT absichtlich, ist rechnerspezifisch (siehe unten)
modules/
  hyprland.nix, networking.nix      System-Module
  nvidia.nix                        nur für das echte ThinkPad
  vm-guest.nix                      nur für die VM (QEMU-Guest-Agent, SPICE)
home/kev/
  home.nix                          Home-Manager, importiert alle Module
  hyprland.nix, waybar.nix, wofi.nix, mako.nix, kitty.nix,
  zsh.nix, neovim.nix, vscode.nix, pyprland.nix, apps.nix
  dotfiles/nvim/                    deine Neovim-Config (als Link eingebunden)
```

## Zwei Ausgaben

| Ausgabe | Zweck |
|---|---|
| `thinkpad-nixos` | echtes ThinkPad, mit NVIDIA Optimus/Offload |
| `thinkpad-nixos-vm` | Testsystem in der VM, **ohne** NVIDIA |

Gib den Namen beim Bauen immer ausdrücklich an. Ohne Angabe wählt `nixos-rebuild` anhand des Hostnamens `thinkpad-nixos` und würde in der VM `nvidia.nix` laden.

## Bestehende VM aktualisieren

`hosts/` gehört **nicht** in den Abgleich. `hardware-configuration.nix` und die LUKS-UUID in `configuration.nix` sind in der VM bereits korrekt. Würdest du sie überschreiben, bootet die VM nicht mehr.

```bash
# In der VM: SSH temporär aktivieren (services.openssh.enable = true;), neu bauen, IP herausfinden
ip -4 addr show | grep inet

# Auf dem Host (IP anpassen). Das Verzeichnis "hosts/" wird übersprungen.
rsync -av --exclude 'hosts/' --exclude '.git/' \
  ~/Documents/nix/nixos-config/ kev@192.168.122.X:nixos-config/

# In der VM:
cd ~/nixos-config
git add -A        # Flakes sehen nur von Git erfasste Dateien
nixos-rebuild switch --flake .#thinkpad-nixos-vm --sudo
```

Liegt das Repo in der VM noch unter `/etc/nixos`, verschiebst du es vorher nach `~/nixos-config` (siehe `guide/14-installation.md`, Abschnitt 14.3).

> ⚠️ In `hosts/thinkpad-nixos/configuration.nix` steht **kein** aktiver Passwort-Hash. Setze das Passwort mit `passwd kev` bzw. trage einen echten Hash ein. Einen Platzhalter-Hash darfst du nicht verwenden, er sperrt dich aus.

## Echtes ThinkPad installieren

1. `hardware-configuration.nix` aus `nixos-generate-config --root /mnt` nach `hosts/thinkpad-nixos/` kopieren.
2. In `configuration.nix` die LUKS-UUID eintragen (`blkid /dev/sda2`) und einen Passwort-Hash setzen.
3. In `modules/nvidia.nix` die PCI-Bus-IDs prüfen (`lspci | grep -E "VGA|3D"`, Werte dezimal).
4. `nixos-install --flake .#thinkpad-nixos`

Vollständiger Ablauf: `../guide/14-installation.md`.

## Shell-Vorschläge in Kitty

Zsh-Autosuggestions erscheinen in gedämpftem Tokyo-Night-Grau,
damit sie sich von der normalen Eingabe unterscheiden. Nach dem Akzeptieren
mit Pfeil rechts wird der übernommene Text wieder normal dargestellt. Der Stil wird in
`home/kev/zsh.nix` über `programs.zsh.autosuggestion.highlight` festgelegt;
die Farbe stammt aus `home/kev/palette.nix`.
Nach einem Rebuild mit `nrs` die Shell mit `exec zsh` neu starten.

## JDownloader

JDownloader ist als eigenes Home-Manager-Modul in `home/kev/jdownloader.nix` enthalten,
da die gepinnten Nixpkgs kein JDownloader-Paket anbieten. Verwendet wird der
[offizielle Launcher](https://installer.jdownloader.org/JDownloader.jar)
mit festem SHA-256-Hash und Java 21. Nach einem
`nixos-rebuild switch --flake .#thinkpad-nixos --sudo` (in der VM:
`thinkpad-nixos-vm`) kannst du ihn über den App-Launcher oder mit
`jdownloader` starten. Beim ersten Start benötigt er Internet für seine Updates.
Launcher, Updates und Einstellungen liegen beschreibbar unter
`${XDG_DATA_HOME:-~/.local/share}/jdownloader`, nicht im Nix-Store.
JDownloader aktualisiert sich dort selbst; diese Updates sind nicht durch
`flake.lock` fixiert. Ändert sich der offizielle Launcher, muss sein Hash in
der Paketdefinition bewusst aktualisiert werden.

Für das Java-Tray-Symbol startet der User-Dienst `xembedsniproxy` mit der
grafischen Sitzung. Er übersetzt XEmbed nach StatusNotifierItem für Waybar.
Das Programm stammt aus `kdePackages.plasma-workspace`; eine Plasma-Sitzung
wird dadurch nicht aktiviert. Bei `Tray isn't supported!` nach dem Rebuild
den Dienst mit `systemctl --user start xembedsniproxy.service` starten und
JDownloader vollständig beenden und neu starten. Diagnose:
`journalctl --user -u xembedsniproxy.service -b`.

## Nintendo-Emulatoren

Die Emulatoren sind in `home/kev/apps.nix` als Home-Manager-Pakete enthalten:

| Anwendung | Konsolen | Terminal |
|---|---|---|
| mGBA | Game Boy, Game Boy Color, Game Boy Advance | `mgba-qt` |
| RMG (Rosalie's Mupen GUI) | Nintendo 64 | `RMG` |
| Snes9x | SNES / Super Nintendo | `snes9x-gtk` |

Nach `nixos-rebuild switch --flake .#thinkpad-nixos --sudo` stehen sie im
App-Launcher bereit (in der VM stattdessen `thinkpad-nixos-vm` verwenden).
Spiele öffnest du über den Dateidialog des jeweiligen Emulators.
ROMs und BIOS-Dateien sind nicht enthalten; verwende nur Dateien, die du
rechtmäßig nutzen darfst.

## Benutzer-Profilbild

Das gemeinsame Bild liegt unter `home/kev/profile/profile.jpeg`.
Zum Austauschen diese Datei ersetzen und die Konfiguration neu bauen.

- **Benutzerbild:** Home-Manager verlinkt es als `~/.face` und `~/.face.icon`.
  Anwendungen, die diese Konvention unterstützen, können es so anzeigen.
- **SDDM:** Das eigene Theme in `modules/sddm-theme/Main.qml` zeigt das Bild
  oberhalb der Eingabefelder, wenn als Benutzer `kev` eingetragen ist.
  Das Bild wird direkt ins Theme kopiert und ist deshalb auch ohne Zugriff
  auf das Home-Verzeichnis beim Login verfügbar.
- **Hyprlock:** `home/kev/hyprland.nix` zeigt das Bild rund zwischen
  Datum und Passwortfeld.

Das Bild wird in den Nix-Store kopiert und ist dort für lokale Benutzer lesbar.
Die Datei muss für Git-Flakes von Git erfasst sein; beim Veröffentlichen des
Repositories wird damit auch das Bild veröffentlicht.
