{ config, pkgs, ... }:

{
  programs.neovim = {
    enable = true;
    defaultEditor = true; # setzt EDITOR/VISUAL=nvim
    viAlias = true;
    vimAlias = true;

    # Sonst würde Home-Manager eine eigene ~/.config/nvim/init.lua schreiben
    # (sobald extraLuaPackages gesetzt ist) und mit deiner init.lua kollidieren.
    sideloadInitLua = true;

    # Für CopilotChat.nvim (ersetzt den Download in "make tiktoken")
    extraLuaPackages = ps: [ ps.tiktoken_core ];

    # Alles, was Mason bisher installiert hat, plus Build-Werkzeuge für Plugins
    extraPackages = with pkgs; [
      # Build-Werkzeuge: telescope-fzf-native (make), LuaSnip (make install_jsregexp),
      # nvim-treesitter (kompiliert Parser mit gcc, braucht tree-sitter-cli)
      tree-sitter
      gcc
      gnumake
      git
      unzip
      curl

      # Laufzeit für Plugins
      nodejs   # copilot.lua und mehrere LSP-Server
      go       # go.nvim, gopls
      ripgrep  # telescope live_grep
      fd       # telescope find_files

      # LSP-Server aus lua/plugins/lsp.lua
      typescript-language-server   # ts_ls
      typescript
      ruff                         # ruff (LSP + Formatter)
      python3Packages.python-lsp-server  # pylsp
      vscode-langservers-extracted # html, cssls, jsonls
      tailwindcss-language-server  # tailwindcss
      dockerfile-language-server   # dockerls
      terraform-ls                 # terraformls
      yaml-language-server         # yamlls
      lua-language-server          # lua_ls
      gopls                        # gopls
      nil                          # nil_ls (Nix-LSP)

      # Formatter/Linter aus lua/plugins/none-ls.lua
      stylua
      prettier
      eslint_d
      shfmt
      checkmake
      gofumpt
      gotools        # goimports
      golangci-lint
      terraform      # terraform_fmt (unfree, durch allowUnfree erlaubt)
      nixfmt         # nixfmt (Nix-Formatter)
    ];
  };

  # Deine Config wird als Link auf das Flake-Repo eingebunden, nicht in den
  # Nix-Store kopiert. Vorteile: Du kannst sie direkt bearbeiten (ohne Rebuild),
  # und lazy.nvim kann lazy-lock.json aktualisieren.
  # Voraussetzung: Das Repo liegt unter ~/nixos-config.
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/home/kev/dotfiles/nvim";
}
