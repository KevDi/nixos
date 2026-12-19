{ pkgs, ... }:

let
  c = import ./palette.nix;
  # Font-Awesome-Glyphen per Unicode-Escape, damit sie im Quelltext lesbar bleiben
  i = code: builtins.fromJSON ''"\u${code}"'';
in
{
  programs.waybar = {
    enable = true;
    systemd.enable = true;
    settings = {
      mainBar = {
        layer = "top";
        position = "top";
        height = 30;
        margin-top = 6;
        margin-left = 8;
        margin-right = 8;
        spacing = 8;
        modules-left = [
          "hyprland/workspaces"
          "hyprland/submap"
        ];
        modules-center = [ "clock" ];
        modules-right = [
          "cpu"
          "temperature"
          "backlight"
          "network"
          "pulseaudio"
          "battery"
          "tray"
        ];

        "hyprland/workspaces" = {
          format = "{icon}";
          # Entspricht den festen Workspace-Zuweisungen in hyprland.nix
          format-icons = {
            "1" = i "f269"; # Browser
            "2" = i "f120"; # Terminal
            "3" = i "f121"; # Code
            "4" = i "f030"; # Fotos
            "5" = i "f075"; # Chat
            "6" = i "f0e0"; # Mail
            "7" = i "f108"; # VM
            "8" = i "f11b"; # Spiele
            "9" = i "f001"; # Musik
            default = i "f111";
          };
        };
        # Zeigt den aktiven Modus (resize, system, gaps, ...), ersetzt i3-Modus-Anzeige
        "hyprland/submap" = {
          format = "${i "f11c"}  {}";
          tooltip = false;
        };
        cpu = {
          format = "${i "f2db"}  {usage}%";
          interval = 5;
        };
        temperature = {
          critical-threshold = 80;
          format = "${i "f2c9"}  {temperatureC}°C";
        };
        backlight = {
          format = "${i "f185"}  {percent}%";
        };
        clock = {
          format = "${i "f017"}  {:%a %d.%m.  %H:%M}";
          tooltip-format = "{:%A, %d. %B %Y}";
        };
        battery = {
          states = {
            warning = 30;
            critical = 15;
          };
          format = "{icon}  {capacity}%";
          format-charging = "${i "f0e7"}  {capacity}%";
          format-plugged = "${i "f1e6"}  {capacity}%";
          format-icons = [
            (i "f244")
            (i "f243")
            (i "f242")
            (i "f241")
            (i "f240")
          ];
        };
        network = {
          format-wifi = "${i "f1eb"}  {essid}";
          format-ethernet = "${i "f0e8"}  verbunden";
          format-disconnected = "${i "f071"}  offline";
          tooltip-format = "{ifname}: {ipaddr} ({signalStrength}%)";
        };
        pulseaudio = {
          format = "{icon}  {volume}%";
          format-muted = "${i "f026"}  stumm";
          format-icons.default = [
            (i "f027")
            (i "f028")
          ];
          on-click = "pavucontrol";
          on-click-middle = "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle";
        };
        tray = {
          spacing = 8;
          # KDE Connect meldet sich als "Passive", solange kein Gerät verbunden ist;
          # Waybar blendet solche Einträge sonst aus.
          show-passive-items = true;
        };
      };
    };
    style = ''
      * {
        font-family: "Hack Nerd Font";
        font-size: 11px;
      }
      /* GTK-Menüindikatoren brauchen ihre vom Theme vorgegebene Größe und Umrandung. */
      *:not(check):not(radio) {
        border: none;
        min-height: 0;
      }
      window#waybar {
        background: transparent;
        color: #${c.fg};
      }
      /* Jede Gruppe als abgerundete "Insel" */
      #workspaces, #submap, #clock, #cpu, #temperature, #backlight,
      #network, #pulseaudio, #battery, #tray {
        background-color: #${c.bg};
        border: 2px solid #${c.overlay};
        border-radius: 14px;
        padding: 0 12px;
      }
      #workspaces {
        padding: 0 4px;
      }
      #workspaces button {
        padding: 0 8px;
        margin: 3px 2px;
        color: #${c.muted};
        background: transparent;
        border-radius: 10px;
      }
      #workspaces button:hover {
        background-color: #${c.surface};
        color: #${c.fg};
      }
      #workspaces button.active {
        color: #${c.bgDark};
        background: linear-gradient(135deg, #${c.cyan}, #${c.magenta});
      }
      #workspaces button.urgent {
        color: #${c.bgDark};
        background-color: #${c.red};
      }
      #submap {
        color: #${c.bgDark};
        background-color: #${c.orange};
        border-color: #${c.orange};
        font-weight: bold;
      }
      #clock       { color: #${c.cyan};    font-weight: bold; }
      #cpu         { color: #${c.green}; }
      #temperature { color: #${c.yellow}; }
      #backlight   { color: #${c.orange}; }
      #network     { color: #${c.blue}; }
      #pulseaudio  { color: #${c.magenta}; }
      #battery     { color: #${c.green}; }
      #battery.warning:not(.charging)  { color: #${c.yellow}; }
      #battery.critical:not(.charging) { color: #${c.red}; }
      #temperature.critical            { color: #${c.red}; }
      #network.disconnected            { color: #${c.red}; }
      #pulseaudio.muted                { color: #${c.muted}; }
      tooltip {
        background-color: #${c.bg};
        border: 2px solid #${c.blue};
        border-radius: 10px;
      }
    '';
  };
}
