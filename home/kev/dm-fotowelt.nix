{ pkgs, ... }:

let
  installDir = "$HOME/.local/share/dm-fotowelt";
  setupUrl = "https://dls.photoprintit.com/download/Data/1320-de_DE/hps/setup_dm_Foto_by_CEWE.tgz";

  dm-fotowelt = pkgs.buildFHSEnv {
    name = "dm-fotowelt";
    targetPkgs = 
      p: with p; [
        perl
        p7zip
        wget
        curl
        less
        coreutils
        xdg-utils
        procps # pidof: die App fragt damit AutoBookService ab und hängt sonst im Splash
        libx11
        libjpeg
        snappy
        libxcrypt-legacy
        zlib
        openssl
        fontconfig
        freetype
        libxkbcommon
        libGL
        alsa-lib
        nss
        nspr
        libxcb
        libxext
        libxrender
        libxcomposite
        libxdamage
        libxfixes
        libxi
        libxrandr
        libxtst
        libxkbfile
        libice
        libsm
        libxcb-cursor
        libxcb-wm
        libxcb-image
        libxcb-keysyms
        libxcb-render-util
        glib
        libglvnd
        libdrm
        libgbm
        brotli
        libaom
        dbus
        expat
        wayland
        systemdLibs
      ];
    runScript = pkgs.writeShellScript "dm-fotowelt-run" ''
      dir="${installDir}"
      if [ ! -x "$dir/dm Foto by CEWE" ]; then
        tmp="$(mktemp -d)"
        trap 'rm -rf "$tmp"' EXIT
        curl -fsSL -o "$tmp/setup.tgz" "${setupUrl}"
        tar -xzf "$tmp/setup.tgz" -C "$tmp"
        mkdir -p "$dir"
        (cd "$tmp" && perl install.pl --update --keepPackages --installDir="$dir")
      fi
      # Die App bringt ihr eigenes Qt 6.9 mit. Die Qt-Variablen der Sitzung (System-Plugins,
      # Style, Plattform-Theme) würden Plugins anderer Qt-Versionen laden und die Oberfläche brechen.
      unset QT_PLUGIN_PATH QT_STYLE_OVERRIDE QT_QPA_PLATFORMTHEME
      export QT_QPA_PLATFORM=xcb
      cd "$dir"
      exec "./dm Foto by CEWE" "$@"
    '';
  };
  in
  {
    home.packages = [ dm-fotowelt ];

    xdg.desktopEntries.dm-fotowelt = {
      name = "dm Foto by CEWE";
      comment = "Fotobücher, Kalender und Abzüge gestalten";
      exec = "dm-fotowelt %f";
      categories = [ "Graphics" "Photography" ];
      mimeType = [ "application/x-hpc-mcf" ];
      terminal = false;
    };
  }