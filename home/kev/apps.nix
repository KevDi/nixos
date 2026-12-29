{ pkgs, lib, ... }:

{
  programs.git = {
    enable = true;
    settings = {
      user = {
        name = "KevDi";
        email = "kevin.dick91@yahoo.de";
      };
      init.defaultBranch = "main";
      pull.rebase = true;
    };
  };

  # Ein gemeinsamer SSH-Agent als systemd-User-Dienst für alle Terminals und Apps.
  # Den Schlüssel (~/.ssh/id_rsa) legst du von Hand ab; er gehört nicht ins Repo.
  # Die Passphrase wird beim ersten Gebrauch abgefragt, danach hält der Agent den Schlüssel.
  services.ssh-agent.enable = true;
  home.activation.sshConfig = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    run mkdir -p "$HOME/.ssh";
    run rm -f "$HOME/.ssh/config";
    run install -m 600 ${pkgs.writeText "ssh-config" "Host *\n  AddKeysToAgent yes\n"} "$HOME/.ssh/config"
  '';

  # KDE Connect: Daemon und Tray-Symbol (Waybar-Tray) starten mit der Session.
  # Firewall-Ports: siehe modules/hyprland.nix
  services.kdeconnect = {
    enable = true;
    indicator = true;
  };

  # Tray-Symbole erst nach Waybar starten, sonst findet das Programm den Tray-Host nicht
  systemd.user.services.kdeconnect-indicator.Unit.After = [ "waybar.service" ];

  # Der GTK-Dateidialog braucht die Schemas auch im systemd-User-Dienst.
  systemd.user.services.kdeconnect-indicator.Service.Environment = [
    "GSETTINGS_SCHEMA_DIR=${pkgs.gtk3}/share/gsettings-schemas/${pkgs.gtk3.name}/glib-2.0/schemas"
  ];

  # Clipboard Manager: Starten mit der Session
  services.copyq.enable = true;

  # Tray Symbol erst nach waybar
  systemd.user.services.copyq.Unit.After = [ "waybar.service" ];

  # Icon-Theme für Tray-Symbole: Ohne Theme zeigt Waybar KDE-/Qt-Symbole als leere Fläche
  gtk = {
    enable = true;
    theme = {
      name = "Adwaita-dark";
      package = pkgs.gnome-themes-extra;
    };
    iconTheme = {
      name = "breeze-dark";
      package = pkgs.kdePackages.breeze-icons;
    };
    gtk3.extraConfig.gtk-application-prefer-dark-theme = true;
    gtk4.extraConfig.gtk-application-prefer-dark-theme = true;
  };

  dconf.settings."org/gnome/desktop/interface".color-scheme = "prefer-dark";

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
    style.name = "adwaita-dark";
    style.package = pkgs.adwaita-qt6;
  };

  # Synology Drive Client als User-Dienst, startet mit der Hyprland-Session.
  # Das Tray-Symbol erscheint in Waybar. Die Anmeldung richtest du beim ersten Start einmal ein.
  systemd.user.services.synology-drive = {
    Unit = {
      Description = "Synology Drive Client";
      After = [
        "graphical-session.target"
        "waybar.service"
      ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.synology-drive-client}/bin/synology-drive";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  home.packages = with pkgs; [
    # Synchronisation
    synology-drive-client
    kdePackages.breeze-icons # Icons für Tray-Symbole
    adwaita-icon-theme
    # Internet & Kommunikation
    thunderbird
    chromium

    # Sicherheit
    keepassxc

    # Office & Lesen
    libreoffice
    calibre

    # Kreativ / Fotobearbeitung
    darktable
    gimp
    handbrake
    imagination

    # Spiele
    lutris
    wineWow64Packages.stableFull
    winetricks
    mgba # Game Boy, Game Boy Color und Game Boy Advance
    rmg # Nintendo 64
    snes9x-gtk # Super Nintendo

    # Hilfswerkzeuge für den Desktop-Alltag
    grim # Screenshots (Wayland)
    slurp # Bereichsauswahl für Screenshots
    wl-clipboard # Zwischenablage CLI
    brightnessctl # Bildschirmhelligkeit (ThinkPad-Tastenkombinationen)
    pavucontrol # Audio-Mixer GUI
    networkmanagerapplet
    distrobox
    spotify
    veracrypt
    yt-dlp
    python3
    uv
    ruff
    ffmpeg
    galculator
    exiftool

    # C++
    gcc
    gdb
    gnumake
    cmake
    ninja
    pkg-config
    ccache
    conan
    clang-tools
    valgrind

    # Go
    go
    gopls
    delve
    golangci-lint
    gotools
    gofumpt
  ];
}
