{
  config,
  pkgs,
  lib,
  ...
}:

{
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nixpkgs.config.allowUnfree = true;

  # --- Bootloader: systemd-boot + LUKS ---
  boot.loader.systemd-boot.enable = true;
  boot.loader.systemd-boot.configurationLimit = 10; # begrenzt die Einträge im Bootmenü
  boot.loader.efi.canTouchEfiVariables = true;

  # Automatisch aufräumen: Generationen älter als 14 Tage löschen, Store deduplizieren
  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };
  nix.settings.auto-optimise-store = true;

  boot.initrd.luks.devices."cryptroot" = {
    device = "/dev/disk/by-uuid/1e334f67-06e3-4df8-8a25-c2c856f411eb";
    allowDiscards = true; # TRIM für SSDs durch die Verschlüsselung durchreichen
  };

  # Swapfile (im Btrfs-Subvolume @swap angelegt)
  swapDevices = [
    {
      device = "/swap/swapfile";
    }
  ];

  # --- Audio: PipeWire (wpctl in den Hyprland-Keybindings, Waybar-pulseaudio) ---
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    wireplumber.enable = true;
  };

  # --- Energie / ThinkPad ---
  services.upower.enable = true; # Akkustatus für Waybar
  services.thermald.enable = true;
  services.tlp.enable = true;
  services.logind.settings.Login = {
    HandleLidSwitch = "suspend";
    HandleLidSwitchExternalPower = "suspend";
    HandleLidSwitchDocked = "ignore";
  };

  # --- Netzwerk ---
  networking.hostName = "thinkpad-nixos";
  # (NetworkManager-Konfiguration inkl. VPN-Plugins: siehe modules/networking.nix)

  # --- Zeitzone & Locale ---
  time.timeZone = "Europe/Berlin";
  i18n.defaultLocale = "de_DE.UTF-8";

  services.xserver.xkb = {
    layout = "de";
    model = "pc105";
    variant = "";
  };

  console.useXkbConfig = true;

  # --- Grafik (Basis, NVIDIA-Details in modules/nvidia.nix) ---
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # 32-Bit OpenGL (z.B. für ältere/proprietäre Apps)
  };

  # --- Benutzer ---
  # 'nixos-install' fragt nur nach dem root-Passwort, nicht nach dem von "kev".
  # Ohne eines der beiden Felder unten (oder ein manuelles 'passwd kev' nach der
  # Installation) kannst du dich nicht einloggen.
  #
  # Empfohlen: gehashtes Passwort, im Live-System erzeugen mit
  #   nix-shell -p mkpasswd --run "mkpasswd -m sha-512"
  # und hier eintragen (Zeile einkommentieren).
  # ACHTUNG: Einen Platzhalter-Hash NICHT stehen lassen, er sperrt dich aus.
  users.users.kev = {
    isNormalUser = true;
    description = "User";
    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "input"
      "docker"
    ];
    shell = pkgs.zsh;
    # hashedPassword = "$6$...";
    # Einfachere Alternative (Passwort landet im Klartext im Nix-Store, danach per 'passwd' ändern):
    # initialPassword = "changeme";
  };
  programs.zsh.enable = true; # Shell systemweit registrieren

  services.gnome.gnome-keyring.enable = true;
  programs.seahorse.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;
  security.pam.services.hyprlock.enableGnomeKeyring = true;

  programs.steam = {
    enable = true;
    extraPackages = with pkgs; [
      libxxf86vm
      xrandr
    ];
  };

  fileSystems."/mnt/nas" = {
    device = "192.168.178.2:/volume1/Dokumente";
    fsType = "nfs";
    options = [
      "_netdev"
      "nofail"
      "x-systemd.automount"
      "x-systemd.idle-timeout=60"
      "x-systemd.mount-timeout=10s"
    ];
  };

  # --- Display Manager: SDDM mit Wayland-Support ---
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };
  services.displayManager.defaultSession = "hyprland-uwsm";
  services.displayManager.autoLogin.enable = false;

  # --- Nützliche Basis-Pakete systemweit ---
  environment.systemPackages = with pkgs; [
    git
    wget
    curl
    cryptsetup
    btrfs-progs
    file-roller
    unzip
    p7zip
    unrar
    parted
    xxd
    jq
  ];

  # XDG Desktop Portal (für Screensharing, Dateiauswahl-Dialoge etc. unter Wayland)
  xdg.portal.enable = true;
  xdg.portal.extraPortals = [ pkgs.xdg-desktop-portal-gtk ];

  # Hack Nerd Font dient als Haupt-Mono-/Terminal-Font und bringt bereits
  # gepatchte Glyphen (Font Awesome, Powerline, Devicons etc.) für Waybar,
  # Wofi und Kitty mit.
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    nerd-fonts.hack
  ];

  system.stateVersion = "26.11";
}
