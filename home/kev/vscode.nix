{ pkgs, ... }:

{
  programs.vscode = {
    enable = true;
    package =
      (pkgs.vscode.override {
        commandLineArgs = [ "--password-store=gnome-libsecret" ];
      }).fhsWithPackages
        (
          ps: with ps; [
            openssl
            zlib
          ]
        );
    profiles.default = {
      extensions = with pkgs.vscode-extensions; [
        ms-python.python
        ms-python.vscode-pylance
        ms-python.debugpy
        ms-toolsai.jupyter
      ];
      userSettings = {
        "editor.fontFamily" = "'Hack Nerd Font', monospace";
        "editor.fontLigatures" = true;
        "terminal.integrated.fontFamily" = "'Hack Nerd Font'";
      };
    };
  };
}
