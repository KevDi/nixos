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

}
