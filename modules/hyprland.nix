{ pkgs, ... }:

{
  programs.hyprland = {
    enable = true;
    withUWSM = true; # Session läuft als systemd-Target, Autostart über User-Dienste
    xwayland.enable = true; # für Legacy-X11-Anwendungen (z.B. manche VPN-GUIs)
  };

  # Polkit-Agent für grafische Passwort-Abfragen (z.B. NetworkManager, GParted)
  security.polkit.enable = true;

  # PAM-Eintrag für hyprlock (Bildschirmsperre, ersetzt i3lock aus der i3-Config).
  # Bewusst NICHT programs.hyprlock.enable: das würde zusätzlich hypridle
  # aktivieren, das ohne eigene Config nichts sinnvolles tut.
  security.pam.services.hyprlock = { };

  # Dateimanager Thunar mit Plugins für Archive und Wechseldatenträger
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };
  programs.file-roller.enable = true;

  services.gvfs.enable = true; # Papierkorb, USB-Laufwerke, Netzwerkfreigaben (z.B. NAS)
  services.tumbler.enable = true; # Vorschaubilder (Fotos, Videos, PDFs)

  # KDE Connect (Handy-Kopplung): installiert das Paket und öffnet die Firewall-Ports
  # 1714-1764 (TCP/UDP), ohne die sich Geräte im WLAN nicht finden. Der Dienst selbst
  # startet über Home-Manager (siehe home/kev/apps.nix).
  programs.kdeconnect.enable = true;

  # Hinweis für Electron-Apps (VS Code, Thunderbird teilweise), nativ Wayland zu nutzen.
  # Systemweit statt in home.sessionVariables, weil Letztere nur Login-Shells erreichen,
  # nicht die über SDDM/UWSM gestartete Session. Firefox nutzt Wayland von selbst;
  # SDL_VIDEODRIVER wird bewusst nicht gesetzt (kann Spiele wie Stardew Valley stören).
  environment.sessionVariables = {
    NIXOS_OZONE_WL = "1";
    # Mit X11-Fallback, falls ein Qt-Programm kein Wayland-Plugin hat
    QT_QPA_PLATFORM = "wayland;xcb";
    XKB_DEFAULT_LAYOUT = "de";
  };
}
