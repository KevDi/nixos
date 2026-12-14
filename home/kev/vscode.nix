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
      mutableUserSettings = true;
      extensions = with pkgs.vscode-extensions; [
        ms-python.python
        ms-python.vscode-pylance
        ms-python.debugpy
        ms-toolsai.jupyter
        # C++
        ms-vscode.cpptools
        ms-vscode.cmake-tools
        twxs.cmake
        llvm-vs-code-extensions.vscode-clangd
        # Go
        golang.go
        # Docker
        ms-azuretools.vscode-docker
      ];
      userSettings = {
        "editor.fontFamily" = "'Hack Nerd Font', monospace";
        "editor.fontLigatures" = true;
        "terminal.integrated.fontFamily" = "'Hack Nerd Font'";
      };
    };
  };
}
