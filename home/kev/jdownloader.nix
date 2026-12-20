{ pkgs, lib, ... }:

let
  jdownloaderLauncher = pkgs.fetchurl {
    url = "https://installer.jdownloader.org/JDownloader.jar";
    hash = "sha256-sojCWzCOKaogOosczVrlCrAHUqYo2Gx5CHhkqvfTOg0=";
  };
  jdownloader = pkgs.writeShellApplication {
    name = "jdownloader";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.jdk21
    ];
    text = ''
      dir="''${XDG_DATA_HOME:-$HOME/.local/share}/jdownloader"
      mkdir -p "$dir"
      # Der Updater muss den Launcher und weitere Dateien selbst ersetzen können.
      if [ ! -f "$dir/JDownloader.jar" ]; then
        install -m 644 ${jdownloaderLauncher} "$dir/JDownloader.jar"
      fi
      export LD_LIBRARY_PATH="${lib.makeLibraryPath [ pkgs.stdenv.cc.cc.lib ]}''${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"
      cd "$dir"
      exec java -jar "$dir/JDownloader.jar" "$@"
    '';
    meta.license = lib.licenses.unfree;
  };
in
{
  home.packages = [ jdownloader ];

  # Java nutzt XEmbed; Waybars Tray erwartet StatusNotifierItem.
  systemd.user.services.xembedsniproxy = {
    Unit = {
      Description = "XEmbed-Tray-Brücke für Waybar";
      After = [
        "graphical-session.target"
        "waybar.service"
      ];
      PartOf = [ "graphical-session.target" ];
    };
    Service = {
      ExecStart = "${pkgs.kdePackages.plasma-workspace}/bin/xembedsniproxy";
      Environment = [ "QT_QPA_PLATFORM=xcb" ];
      Restart = "on-failure";
    };
    Install.WantedBy = [ "graphical-session.target" ];
  };

  xdg.desktopEntries.jdownloader = {
    name = "JDownloader";
    comment = "Downloads verwalten";
    exec = "jdownloader";
    categories = [
      "Network"
      "FileTransfer"
    ];
    terminal = false;
  };
}
