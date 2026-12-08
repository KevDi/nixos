{ pkgs, ... }:

{
  home.packages = [ pkgs.pyprland ];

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

    # i3: for_window [class="firefox" title=".*(Privater*)"] ... move scratchpad
    #     bindsym mod1+f [class="firefox" title=".*(Privat *)"] scratchpad show
    # Firefox übergibt "--private-window" an die schon laufende Instanz und
    # beendet sich sofort. Deshalb wird das Fenster am Titel statt am Prozess erkannt.
    [scratchpads.firefox-private]
    command = "firefox --private-window"
    match_by = "title"
    title = "re:.*(Privater Modus|Private Browsing).*"
    process_tracking = false
    size = "90% 90%"
    animation = "fromTop"
  '';
}
