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
        libx11
        libjpeg
        snappy
        libxcrypt-compat
        zlib
        openssl
        fontconfig
        freetype
        libxkbcommon
        libGL
        alsa-lib
        nss
        nspr
        xorg.libxcb
        xorg.libXext
        xorg.libXrender
        xorg.libXcomposite
        xorg.libXdamage
        xorg.libXfixes
        xorg.libXi
        xorg.libXrandr
        xorg.libXtst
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