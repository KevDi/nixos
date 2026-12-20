{ pkgs, ... }:

{
  home.username = "kev";
  home.homeDirectory = "/home/kev";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

  home.file.".face".source = ./profile/profile.jpeg;
  home.file.".face.icon".source = ./profile/profile.jpeg;

  # Home-Manager erzeugt ~/.config/fontconfig/conf.d/52-hm-default-fonts.conf. Ohne Einträge
  # bleibt die Datei leer, und Qt-Programme melden "Fontconfig error ... no element found".
  fonts.fontconfig = {
    enable = true;
    defaultFonts.monospace = [ "Hack Nerd Font" ];
  };

  imports = [
    ./zsh.nix
    ./neovim.nix
    ./hyprland.nix
    ./waybar.nix
    ./wofi.nix
    ./mako.nix
    ./pyprland.nix
    ./kitty.nix
    ./vscode.nix
    ./apps.nix
    ./jdownloader.nix
    ./kanshi.nix
    ./dm-fotowelt.nix
  ];

  # Mauszeiger: schlichtes, kleineres Theme statt des Hyprland-Standards.
  # hyprcursor.enable setzt zusätzlich HYPRCURSOR_THEME/SIZE für Hyprland.
  home.pointerCursor = {
    enable = true;
    package = pkgs.bibata-cursors;
    name = "Bibata-Modern-Ice";
    size = 20;
    gtk.enable = true;
    hyprcursor.enable = true;
  };
}
