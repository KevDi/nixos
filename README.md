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

## Benutzer-Profilbild (noch nicht eingerichtet)

Ein Profilbild ist sowohl bei SDDM als auch bei Hyprlock möglich:

- **SDDM:** Das eigene Theme in `modules/sddm-theme/Main.qml` zeigt bisher
  nur Benutzer- und Passwortfeld. Es müsste um eine Bildanzeige erweitert werden.
  Ein Benutzerbild allein, etwa unter `~/.face.icon`, reicht bei diesem Theme nicht.
  Ein Bild im Theme oder unter `/var/lib/AccountsService/icons/kev` ist auch
  zugänglich, wenn das Home-Verzeichnis beim Login noch nicht verfügbar ist.
- **Hyprlock:** In `home/kev/hyprland.nix` lässt sich unter
  `programs.hyprlock.settings.image` ein Bild-Widget mit `path`, `size`,
  `rounding` und `position` ergänzen.

Für beide Anzeigen kann dieselbe PNG-/JPG-Datei verwendet werden. Bei einer
Einbindung über Nix wird das Bild in den Nix-Store kopiert und ist dort für
lokale Benutzer lesbar. Persönliche Bilder nicht unbeabsichtigt ins Git-Repository
aufnehmen.
