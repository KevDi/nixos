{ config, pkgs, ... }:

let
  # Profilordner der separaten Firefox-Instanz; Firefox legt ihn bei --profile nicht selbst an
  privateProfile = "${config.home.homeDirectory}/.mozilla/firefox-private";
in
{
  home.packages = [ pkgs.pyprland ];

  # Legt den Ordner an (Home Manager erzeugt dafür das Elternverzeichnis)
  home.file.".mozilla/firefox-private/.keep".text = "";

  # Daemon als User-Dienst, startet mit der Hyprland-Session (UWSM)
  systemd.user.services.pyprland = {
    Unit = {
      Description = "Pyprland (Hyprland-Scratchpads)";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.pyprland}/bin/pypr";
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  xdg.configFile."pypr/config.toml".text = ''
    [pyprland]
    plugins = ["scratchpads"]

    # i3: for_window [instance="keepassxc"] floating enable, resize set 800 800, move scratchpad
    #     bindsym mod1+k [instance="keepassxc"] scratchpad show
    [scratchpads.keepass]
    command = "keepassxc"
    class = "org.keepassxc.KeePassXC"
    size = "45% 75%"
    animation = "fromTop"
    pinned = false
    # Beim Start von pyprland mitstarten (versteckt). Ein zweiter Start von außen
    # (z. B. exec_cmd) würde ins Leere laufen: KeePassXC erlaubt nur eine Instanz.
    lazy = false

    # i3: for_window [class="firefox" title=".*(Privater*)"] ... move scratchpad
    #     bindsym mod1+f [class="firefox" title=".*(Privat *)"] scratchpad show
    # Eigene Firefox-Instanz mit eigenem Profil und eigener Fensterklasse. Ein normales
    # "firefox --private-window" würde an die laufende Instanz übergeben; das neue Fenster
    # hätte dann zunächst keinen erkennbaren Titel, und Float-/Größenregeln griffen nicht.
    [scratchpads.firefox-private]
    command = "firefox --no-remote --new-instance --name firefox-private --profile ${privateProfile} --private-window"
    class = "firefox-private"
    size = "90% 90%"
    animation = "fromTop"
    pinned = false

    [scratchpads.chromium-private]
    command = "chromium --incognito --user-data-dir=${config.home.homeDirectory}/.config/chromium-private --class=chromium-private --ozone-platfrom=wayland"
    class = "chromium-private"
    size = "90% 90%"
    animation = "fromTop"
    pinned = false
  '';
}
