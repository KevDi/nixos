{ pkgs, ... }:

let
  c = import ./palette.nix;
in
{
  services.mako = {
    enable = true;
    settings = {
      font = "Hack Nerd Font 11";
      default-timeout = 5000;
      border-radius = 12;
      border-size = 2;
      margin = "12";
      padding = "12";
      width = 340;
      background-color = "#${c.bg}";
      text-color = "#${c.fg}";
      border-color = "#${c.blue}";
      progress-color = "over #${c.surface}";

      "urgency=low" = {
        border-color = "#${c.muted}";
      };
      "urgency=high" = {
        border-color = "#${c.red}";
        default-timeout = 0;
      };
    };
  };
}
