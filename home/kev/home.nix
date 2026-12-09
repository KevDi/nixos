{ pkgs, ... }:

{
  home.username = "kev";
  home.homeDirectory = "/home/kev";
  home.stateVersion = "26.11";

  programs.home-manager.enable = true;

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
