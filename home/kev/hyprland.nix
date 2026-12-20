{ config, pkgs, ... }:

let
  c = import ./palette.nix;
in
{
  # Polkit-Agent (grafische Passwortabfragen) als systemd-User-Dienst,
  # startet automatisch mit der Hyprland-Session.
  services.hyprpolkitagent.enable = true;

  # Weitere Autostarts als systemd-User-Dienste (statt exec_cmd), damit sie mit
  # `systemctl --user restart <name>` neu gestartet werden können und Logs im Journal haben.
  # Waybar, mako und pyprland: siehe waybar.nix, mako.nix, pyprland.nix
  services.network-manager-applet.enable = true;

  # Hintergrundbild (ersetzt `nitrogen --restore`). Datei muss auf dem System liegen.
  services.hyprpaper = {
    enable = true;
    settings = {
      splash = false;
      wallpaper = [
        {
          monitor = "";
          path = "${./wallpaper/wallpaper.jpg}";
        }
      ];
    };
  };

  # Idle-Verwaltung: sperren, dann in den Standby (i3: auskommentiertes xautolock)
  services.hypridle = {
    enable = true;
    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session"; # sperren, bevor der Rechner schläft
        after_sleep_cmd = "";
      };
      listener = [
        {
          timeout = 300;
          on-timeout = "loginctl lock-session";
        }
        {
          # hyprctl dispatch erwartet seit Hyprland 0.55 einen Lua-Ausdruck
          timeout = 330;
          on-timeout = ''hyprctl dispatch 'hl.dsp.dpms({ action = "off" })' '';
          on-resume = ''hyprctl dispatch 'hl.dsp.dpms({ action = "on" })' '';
        }
        {
          timeout = 900;
          on-timeout = "systemctl suspend";
        }
      ];
    };
  };

  # Bildschirmsperre (ersetzt i3lock). PAM-Eintrag: siehe modules/hyprland.nix
  programs.hyprlock = {
    enable = true;
    settings = {
      background = [
        {
          color = "rgb(${c.bg})"; # Fallback, solange das Bild nicht geladen ist
          path = "${./wallpaper/lock.jpg}";
          blur_passes = 0; # Blur ist auf dem T450s zu teuer
        }
      ];
      image = [
        {
          path = "${./profile/profile.jpeg}";
          size = 112;
          rounding = -1;
          border_size = 2;
          border_color = "rgb(${c.blue})";
          position = "0, 40";
          halign = "center";
          valign = "center";
        }
      ];
      label = [
        {
          text = "$TIME";
          color = "rgb(${c.fg})";
          font_size = 80;
          font_family = "Hack Nerd Font";
          position = "0, 240";
          halign = "center";
          valign = "center";
        }
        {
          text = "cmd[update:60000] date +'%A, %d. %B'";
          color = "rgb(${c.muted})";
          font_size = 20;
          font_family = "Hack Nerd Font";
          position = "0, 170";
          halign = "center";
          valign = "center";
        }
      ];
      input-field = [
        {
          size = "320, 56";
          position = "0, -80";
          halign = "center";
          valign = "center";
          rounding = 16;
          outline_thickness = 2;
          dots_size = 0.25;
          dots_spacing = 0.3;
          placeholder_text = "Passwort";
          outer_color = "rgb(${c.blue})";
          inner_color = "rgb(${c.surface})";
          font_color = "rgb(${c.fg})";
          check_color = "rgb(${c.cyan})";
          fail_color = "rgb(${c.red})";
        }
      ];
    };
  };

  home.packages = with pkgs; [
    libnotify # notify-send, für die Split-/Modus-Hinweise wie in deiner i3-Config
  ];

  wayland.windowManager.hyprland = {
    enable = true;
    xwayland.enable = true;
    configType = "lua"; # explizit, entspricht dem Default ab stateVersion 26.05

    # Hyprland selbst kommt aus dem NixOS-Modul (programs.hyprland mit UWSM).
    # Kein zweites Paket, und kein eigenes systemd-Target: das übernimmt UWSM.
    package = null;
    portalPackage = null;
    systemd.enable = false;

    # Natives Lua, wird 1:1 in ~/.config/hypr/hyprland.lua geschrieben.
    extraConfig = ''
      ------------------
      ---- MONITORE ----
      ------------------
      -- Leerer output = gilt für alle Ausgänge. "preferred"/"auto" funktioniert
      -- sowohl in der VM (Virtual-1) als auch auf dem T450s-Panel (eDP-1).
      hl.monitor({
        output   = "",
        mode     = "preferred",
        position = "auto",
        scale    = 1,
      })

      -------------------
      ---- PROGRAMME ----
      -------------------
      local mainMod  = "SUPER"   -- i3: set $mod Mod4
      local terminal = "kitty"   -- i3: urxvt
      local menu     = "wofi --show drun"  -- i3: rofi -show drun
      local locker   = "loginctl lock-session"  -- i3: i3lock (hypridle startet hyprlock)
      local pypr     = "pypr"

      -- Autostart: Dienste (waybar, mako, pyprland, hyprpaper, hypridle, nm-applet,
      -- hyprpolkitagent) laufen als systemd-User-Dienste. Nur Programme mit Fenster
      -- starten hier; die Window-Rules unten legen sie auf Workspace 1 bzw. 2.
      hl.on("hyprland.start", function()
        hl.exec_cmd("firefox")
        hl.exec_cmd(terminal)
        hl.exec_cmd("thunderbird")
      end)

      --------------------------------
      ---- AUSSEHEN / VERHALTEN ----
      --------------------------------
      -- Gaps (i3: gaps inner 10 / outer -4  ->  10 px zwischen Fenstern, ~6 px zum Rand).
      -- Als Variablen, damit der Gaps-Modus (SUPER+SHIFT+G) sie zur Laufzeit ändern kann.
      local gaps = { inner = 8, outer = 12 }

      hl.config({
        general = {
          gaps_in     = gaps.inner,
          gaps_out    = gaps.outer,
          border_size = 2,
          col = {
            -- Farbverlauf für das aktive Fenster, dezent für alle anderen
            active_border   = { colors = { "rgb(${c.cyan})", "rgb(${c.magenta})" }, angle = 45 },
            inactive_border = "rgb(${c.overlay})",
          },
          layout = "dwindle",
        },
        -- Blur, Schatten und Animationen sind absichtlich aus: die Intel-GPU des T450s
        -- ist dafür zu schwach. Zum Ausprobieren jeweils auf true setzen.
        decoration = {
          rounding = 10,
          blur   = { enabled = false },
          shadow = { enabled = false },
        },
        animations = {
          enabled = false,
        },
        input = {
          kb_layout    = "de",
          follow_mouse = 1,
          numlock_by_default = true,
          touchpad = {
            natural_scroll = true,
          },
        },
        cursor = {
          no_warps = true,
        },
        binds = {
          workspace_back_and_forth    = true, -- i3: workspace_auto_back_and_forth yes
          movefocus_cycles_groupfirst = true, -- Fokus wandert erst durch Tabs (Gruppen)
        },
        misc = {
          focus_on_activate = true, -- i3: for_window [urgent=latest] focus
        },
      })

      -- i3: smart_gaps on  ->  keine Gaps, wenn nur ein Fenster auf dem Workspace ist
      -- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0, no_rounding = true, no_border = true })
      hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0, no_rounding = true, no_border = true })

      ---------------------
      ---- KEYBINDINGS ----
      ---------------------
      hl.bind(mainMod .. " + Return",    hl.dsp.exec_cmd(terminal))
      hl.bind(mainMod .. " + SHIFT + Q", hl.dsp.window.close())          -- i3: kill
      hl.bind(mainMod .. " + D",         hl.dsp.exec_cmd(menu))
      hl.bind(mainMod .. " + SHIFT + D", hl.dsp.exec_cmd("thunar"))

      -- Fokus: i3-Standardbelegung j/k/l/ö (NICHT vim-hjkl) + Pfeiltasten.
      -- i3 nutzte "semicolon"; auf deutschem Layout liegt an dieser Stelle das "ö".
      local dirs = {
        { key = "J",          dir = "left"  },
        { key = "K",          dir = "down"  },
        { key = "L",          dir = "up"    },
        { key = "odiaeresis", dir = "right" },
        { key = "left",       dir = "left"  },
        { key = "down",       dir = "down"  },
        { key = "up",         dir = "up"    },
        { key = "right",      dir = "right" },
      }
      for _, d in ipairs(dirs) do
        hl.bind(mainMod .. " + " .. d.key,             hl.dsp.focus({ direction = d.dir }))
        hl.bind(mainMod .. " + SHIFT + " .. d.key,     hl.dsp.window.move({ direction = d.dir }))
      end

      -- Workspace hin und zurück
      hl.bind(mainMod .. " + B",         hl.dsp.focus({ workspace = "previous" }))
      hl.bind(mainMod .. " + SHIFT + B", hl.dsp.window.move({ workspace = "previous" }))

      -- Split-Richtung für das nächste Fenster (i3: split h / split v / split toggle)
      hl.bind(mainMod .. " + H", function()
        hl.dispatch(hl.dsp.layout("preselect r"))
        hl.exec_cmd("notify-send 'tile horizontally'")
      end)
      hl.bind(mainMod .. " + V", function()
        hl.dispatch(hl.dsp.layout("preselect d"))
        hl.exec_cmd("notify-send 'tile vertically'")
      end)
      hl.bind(mainMod .. " + Q", hl.dsp.layout("togglesplit"))
      hl.bind(mainMod .. " + E", hl.dsp.layout("togglesplit"))  -- i3: layout toggle split

      hl.bind(mainMod .. " + F",             hl.dsp.window.fullscreen())
      hl.bind(mainMod .. " + W",             hl.dsp.group.toggle())   -- i3: layout tabbed
      hl.bind(mainMod .. " + SHIFT + space", hl.dsp.window.float({ action = "toggle" }))
      hl.bind(mainMod .. " + space",         hl.dsp.window.cycle_next())
      hl.bind(mainMod .. " + SHIFT + S",     hl.dsp.window.pin())     -- i3: sticky toggle

      -- i3-Scratchpad: beliebiges Fenster wegschieben / wieder anzeigen.
      -- Umgesetzt über Hyprlands eingebauten Special Workspace "scratchpad".
      hl.bind(mainMod .. " + SHIFT + minus", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }))
      hl.bind(mainMod .. " + minus",         hl.dsp.workspace.toggle_special("scratchpad"))

      -- App-Scratchpads (i3: mod1+k, mod1+f) über pyprland, siehe pyprland.nix
      hl.bind("ALT + K",         hl.dsp.exec_cmd(pypr .. " toggle keepass"))
      hl.bind("ALT + F",         hl.dsp.exec_cmd(pypr .. " toggle firefox-private"))
      hl.bind("ALT + C",         hl.dsp.exec_cmd(pypr .. " toggle chromium-private"))

      -- Workspaces 1-9:
      --   SUPER+N         -> Workspace wechseln
      --   SUPER+CTRL+N    -> Fenster verschieben, dableiben (i3: move container to workspace)
      --   SUPER+SHIFT+N   -> Fenster verschieben und mitgehen
      for i = 1, 9 do
        hl.bind(mainMod .. " + " .. i,           hl.dsp.focus({ workspace = i }))
        hl.bind(mainMod .. " + CTRL + " .. i,    hl.dsp.window.move({ workspace = i, follow = false }))
        hl.bind(mainMod .. " + SHIFT + " .. i,   hl.dsp.window.move({ workspace = i }))
      end
      hl.bind(mainMod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))  -- i3: workspace next
      hl.bind(mainMod .. " + CTRL + left",  hl.dsp.focus({ workspace = "e-1" }))  -- i3: workspace prev

      -- Fenster mit SUPER + linke/rechte Maustaste verschieben/skalieren (i3: floating_modifier)
      hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
      hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

      -- Config neu laden (i3: reload / restart)
      hl.bind(mainMod .. " + SHIFT + C", hl.dsp.reload_config())
      hl.bind(mainMod .. " + SHIFT + R", hl.dsp.reload_config())

      -- Statusleiste neu starten (i3: $mod+p startete polybar)
      hl.bind(mainMod .. " + P", hl.dsp.exec_cmd("systemctl --user restart waybar"))

      -- Beenden mit Rückfrage (i3: i3-nagbar). Y oder Return beendet, Escape bricht ab.
      hl.define_submap("confirm-exit", "reset", function()
        hl.bind("Y",      hl.dsp.exec_cmd("uwsm stop"))
        hl.bind("Return", hl.dsp.exec_cmd("uwsm stop"))
        hl.bind("Escape", hl.dsp.submap("reset"))
      end)
      hl.bind(mainMod .. " + SHIFT + E", function()
        hl.exec_cmd("notify-send 'Hyprland beenden?' 'Y/Return = ja, Escape = abbrechen'")
        hl.dispatch(hl.dsp.submap("confirm-exit"))
      end)

      -- System-Modus (i3: $mod+Insert -> mode "$mode_system").
      -- Der Parameter "reset" springt nach jeder Taste zurück in den Normalmodus.
      hl.define_submap("system", "reset", function()
        hl.bind("L",         hl.dsp.exec_cmd(locker))
        hl.bind("E",         hl.dsp.exec_cmd("uwsm stop"))
        hl.bind("S",         hl.dsp.exec_cmd("systemctl suspend"))        hl.bind("R",         hl.dsp.exec_cmd("systemctl reboot"))
        hl.bind("SHIFT + S", hl.dsp.exec_cmd("systemctl poweroff"))
        hl.bind("Return",    hl.dsp.submap("reset"))
        hl.bind("Escape",    hl.dsp.submap("reset"))
      end)
      hl.bind(mainMod .. " + Insert", function()
        hl.exec_cmd("notify-send 'System' '(l)ock, (e)xit, (s)uspend, (r)eboot, (Shift+s)hutdown'")
        hl.dispatch(hl.dsp.submap("system"))
      end)

      -- Resize-Modus (i3: $mod+r -> mode "resize"), bleibt aktiv bis Return/Escape
      hl.define_submap("resize", function()
        hl.bind("J",          hl.dsp.window.resize({ x = -20, y = 0,   relative = true }), { repeating = true })
        hl.bind("odiaeresis", hl.dsp.window.resize({ x = 20,  y = 0,   relative = true }), { repeating = true })
        hl.bind("K",          hl.dsp.window.resize({ x = 0,   y = 20,  relative = true }), { repeating = true })
        hl.bind("L",          hl.dsp.window.resize({ x = 0,   y = -20, relative = true }), { repeating = true })
        hl.bind("left",       hl.dsp.window.resize({ x = -40, y = 0,   relative = true }), { repeating = true })
        hl.bind("right",      hl.dsp.window.resize({ x = 40,  y = 0,   relative = true }), { repeating = true })
        hl.bind("down",       hl.dsp.window.resize({ x = 0,   y = 40,  relative = true }), { repeating = true })
        hl.bind("up",         hl.dsp.window.resize({ x = 0,   y = -40, relative = true }), { repeating = true })
        hl.bind("Return",     hl.dsp.submap("reset"))
        hl.bind("Escape",     hl.dsp.submap("reset"))
      end)
      hl.bind(mainMod .. " + R", hl.dsp.submap("resize"))

      -- Gaps-Modus (i3: $mod+Shift+g, dann o/i und +, -, 0). Wirkt global, nicht pro Workspace.
      local function setGaps(kind, value)
        gaps[kind] = math.max(0, value)
        hl.config({ general = { gaps_in = gaps.inner, gaps_out = gaps.outer } })
      end
      local function gapsSubmap(name, kind)
        hl.define_submap(name, function()
          hl.bind("plus",   function() setGaps(kind, gaps[kind] + 5) end, { repeating = true })
          hl.bind("minus",  function() setGaps(kind, gaps[kind] - 5) end, { repeating = true })
          hl.bind("0",      function() setGaps(kind, 0) end)
          hl.bind("Return", hl.dsp.submap("reset"))
          hl.bind("Escape", hl.dsp.submap("reset"))
        end)
      end
      gapsSubmap("gaps-inner", "inner")
      gapsSubmap("gaps-outer", "outer")
      hl.define_submap("gaps", function()
        hl.bind("O",      hl.dsp.submap("gaps-outer"))
        hl.bind("I",      hl.dsp.submap("gaps-inner"))
        hl.bind("Return", hl.dsp.submap("reset"))
        hl.bind("Escape", hl.dsp.submap("reset"))
      end)
      hl.bind(mainMod .. " + SHIFT + G", hl.dsp.submap("gaps"))

      -- ThinkPad-Funktionstasten (i3: pactl/brightnessctl)
      hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl set 5%+"),                         { locked = true, repeating = true })
      hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl set 5%-"),                         { locked = true, repeating = true })
      hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
      hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ 0 && wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
      hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true })

      ---------------------------------
      ---- FENSTER-REGELN (i3: for_window / assign) ----
      ---------------------------------
      -- Hyprland vergleicht Klassen per vollständigem Regex-Match (RE2),
      -- (?i) macht ihn unabhängig von Groß-/Kleinschreibung.
      hl.window_rule({ name = "suppress-maximize", match = { class = ".*" }, suppress_event = "maximize" })
      hl.window_rule({
        name  = "float-tools",
        match = { class = "(?i).*(pavucontrol|gparted|simple-?scan|galculator|system-config-printer|virtualbox|nm-connection-editor).*" },
        float = true,
      })
      hl.window_rule({ name = "float-alsamixer",     match = { title = ".*alsamixer.*" },      float = true })
      hl.window_rule({ name = "float-file-transfer", match = { title = "File Transfer.*" },    float = true })
      -- Scratchpad-Fenster müssen floating sein (i3: "floating enable")
      hl.window_rule({ name = "float-keepass",       match = { class = "org.keepassxc.KeePassXC" }, float = true })
      hl.window_rule({ name = "float-firefox-private", match = { class = "firefox-private" }, float = true })
      hl.window_rule({ name = "float-chromium-private", match = { class = "chromium-private" }, float = true })

      -- Feste Workspaces (i3: assign). "silent" = Fenster landet dort, ohne dass du hinwechselst.
      -- Private Firefox-Fenster sind ausgenommen, die gehören ins Scratchpad.
      hl.window_rule({
        name  = "ws1-browser",
        match = { class = "(?i)(firefox|chromium)", title = "negative:.*(Privater Modus|Private Browsing).*" },
        workspace = "1 silent",
      })
      hl.window_rule({ name = "ws2-terminal",    match = { class = "kitty" },                             workspace = "2 silent" })
      hl.window_rule({ name = "ws3-code",        match = { class = "(?i)code(-url-handler)?" },           workspace = "3 silent" })
      hl.window_rule({ name = "ws4-photo",       match = { class = "(?i).*(darktable|geeqie|rapid-photo-downloader).*" }, workspace = "4 silent" })
      hl.window_rule({ name = "ws5-chat",        match = { class = "(?i).*(hexchat|slack).*" },           workspace = "5 silent" })
      hl.window_rule({ name = "ws6-mail",        match = { class = "(?i).*thunderbird.*" },               workspace = "6 silent" })
      hl.window_rule({ name = "ws7-vm",          match = { class = "(?i).*virtualbox.*" },                workspace = "7 silent" })
      hl.window_rule({ name = "ws9-music",       match = { class = "(?i).*(spotify|pragha).*" },          workspace = "9 silent" })
    '';
  };
}
