{ pkgs, ... }:

{
  programs.vscode = {
    enable = true;
    profiles.default.userSettings = {
      "editor.fontFamily" = "'Hack Nerd Font', monospace";
      "editor.fontLigatures" = true;
      "terminal.integrated.fontFamily" = "'Hack Nerd Font'";
    };
  };
}
