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

  # Ein gemeinsamer SSH-Agent als systemd-User-Dienst für alle Terminals und Apps.
  # Den Schlüssel (~/.ssh/id_rsa) legst du von Hand ab; er gehört nicht ins Repo.
  # Die Passphrase wird beim ersten Gebrauch abgefragt, danach hält der Agent den Schlüssel.
  services.ssh-agent.enable = true;
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    matchBlocks."*".addKeysToAgent = "yes";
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
