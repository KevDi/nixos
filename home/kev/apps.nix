{ pkgs, ... }:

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

  home.packages = with pkgs; [
    # Internet & Kommunikation
    firefox
    thunderbird

    # Sicherheit
    keepassxc

    # Office & Lesen
    libreoffice
    calibre

    # Kreativ / Fotobearbeitung
    darktable
    gimp

    # Hilfswerkzeuge für den Desktop-Alltag
    grim          # Screenshots (Wayland)
    slurp         # Bereichsauswahl für Screenshots
    wl-clipboard  # Zwischenablage CLI
    brightnessctl # Bildschirmhelligkeit (ThinkPad-Tastenkombinationen)
    pavucontrol   # Audio-Mixer GUI
    networkmanagerapplet
  ];
}
