{ config, pkgs, ... }:

let
  c = import ./palette.nix;
in
{
  programs.zsh = {
    enable = true;
    enableCompletion = true; # ersetzt "autoload -Uz compinit; compinit"

    # Ersetzt das Oh-My-Zsh-Custom-Plugin "zsh-autosuggestions" aus ~/.oh-my-zsh/custom
    autosuggestion = {
      enable = true;
      highlight = "fg=#${c.muted},italic"; # Vorschläge von der eigenen Eingabe abheben
    };

    oh-my-zsh = {
      enable = true;
      theme = "gnzh";
      plugins = [
        "vscode"
        "common-aliases"
        "dircycle"
        "docker"
        "mvn"
        "dirhistory"
        "encode64"
        "python"
        "sudo"
        "systemd"
        "web-search"
        "git"
        "golang"
      ];
      # Wird vor dem Laden von Oh-My-Zsh gesetzt
      extraConfig = ''
        ENABLE_CORRECTION="true"
        COMPLETION_WAITING_DOTS="true"
      '';
    };

    sessionVariables = {
      PAGER = "less";
      MOVPLAY = "vlc";
      PICVIEW = "imv";      # vorher feh (X11), imv ist der Wayland-Bildbetrachter
      TERMINAL = "kitty";   # vorher urxvt
      BROWSER = "firefox";  # wurde in der alten .zshrc genutzt, aber nie gesetzt
      # EDITOR/VISUAL = nvim setzt programs.neovim.defaultEditor (neovim.nix)
    };

    shellAliases = {
      ## System
      keys = "wev"; # vorher xev (X11)
      unblock-wireless = "rfkill unblock all && nmcli radio wifi on";
      toggle-wifi = "nmcli radio wifi off && nmcli radio wifi on";
      df = "df -h";

      ## NixOS (Flake-Ausgabe kommt aus $NIXOS_HOST, in der VM per modules/vm-guest.nix gesetzt)
      nrs = "nixos-rebuild switch --flake ~/nixos-config#\${NIXOS_HOST:-thinkpad-nixos} --sudo";
      nrb = "nixos-rebuild build --flake ~/nixos-config#\${NIXOS_HOST:-thinkpad-nixos}";
      nrt = "nixos-rebuild test --flake ~/nixos-config#\${NIXOS_HOST:-thinkpad-nixos} --sudo";
      nup = "nix flake update --flake ~/nixos-config && nrs";
      nrollback = "nixos-rebuild switch --rollback --sudo";
      ngc = "sudo nix-collect-garbage --delete-older-than 14d";
      Nix = "cd ~/nixos-config";

      ## Configs
      Config = "cd ~/.config";

      ## Fonts
      Fonts = "fc-cache -vf ~/.fonts";
      font-check = ''echo "\ue0b0 \u00b1 \ue0a0 \u2718 \u26a1 \u2699"'';

      ## NFS
      mountNFS = "sudo mount 172.16.16.24:/srv/data /mnt";
      umountNFS = "sudo umount /mnt";

      ## Packages
      gz = "tar -xzvf";
      xz = "tar -xJvf";
      bz = "tar -xvjf";
      bz2 = "tar -jxvf";

      ## Directories
      C = "clear";
      se = "sudo nvim";
      e = "nvim";
      k = "exit";
      lsTrash = "ls ~/.local/share/Trash/files/";
      cdTrash = "cd ~/.local/share/Trash/files/";
      D = "cd ~/Downloads";
      lD = "ls ~/Downloads";

      ## Configs bearbeiten: zeigen jetzt auf die Dateien im Flake-Repo
      eZ = "nvim ~/nixos-config/home/kev/zsh.nix";
      Z = "exec zsh";
      eV = "nvim ~/nixos-config/home/kev/dotfiles/nvim/init.lua";
      eI = "nvim ~/nixos-config/home/kev/hyprland.nix";
      eP = "nvim ~/nixos-config/home/kev/waybar.nix";

      ## Scripts
      activate = "chmod 755";
      dc = "docker-compose";
      python = "python3";
    };

    initContent = ''
      # Dateiendungen direkt öffnen (z.B. "./bild.png" startet $PICVIEW)
      for ext in html org php com net no de; do alias -s $ext=$BROWSER; done
      for ext in txt tex PKGBUILD; do alias -s $ext=$EDITOR; done
      for ext in png jpg gif; do alias -s $ext=$PICVIEW; done
      for ext in mpg wmv avi mkv; do alias -s $ext=$MOVPLAY; done

      # Lokale, nicht versionierte Einstellungen (z.B. Zugangsdaten)
      [[ -f ~/.zshrc.local ]] && source ~/.zshrc.local
    '';
  };

  # Ersetzt die PATH-Zeile aus der alten .zshrc
  home.sessionPath = [
    "$HOME/.bin"
    "$HOME/.local/bin"
    "$HOME/go/bin"
  ];

  home.packages = with pkgs; [
    wev # Tastencodes anzeigen (Alias "keys")
    imv # Bildbetrachter ($PICVIEW)
    vlc # Videoplayer ($MOVPLAY)
  ];
}
