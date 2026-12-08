{ pkgs, ... }:

let
  c = import ./palette.nix;
in
{
  programs.wofi = {
    enable = true;
    style = ''
      * {
        font-family: "Hack Nerd Font";
        font-size: 14px;
      }
      window {
        background-color: #${c.bg};
        border: 2px solid #${c.blue};
        border-radius: 16px;
      }
      #outer {
        margin: 12px;
      }
      #input {
        background-color: #${c.surface};
        color: #${c.fg};
        border: 2px solid #${c.overlay};
        border-radius: 10px;
        padding: 8px 12px;
        margin-bottom: 10px;
        box-shadow: none;
      }
      #input:focus {
        border-color: #${c.magenta};
      }
      #inner-box, #scroll {
        background-color: transparent;
      }
      #entry {
        padding: 6px 10px;
        border-radius: 10px;
        color: #${c.fg};
      }
      #entry:selected {
        background: linear-gradient(90deg, #${c.blue}, #${c.magenta});
      }
      #entry:selected #text {
        color: #${c.bgDark};
        font-weight: bold;
      }
      #text {
        color: #${c.fg};
        margin-left: 8px;
      }
    '';
    settings = {
      # Prozent der Bildschirmgröße statt fester Pixel (passt auf 1024x768 und 1920x1080)
      width = "40%";
      height = "45%";
      location = "center";
      show = "drun";
      prompt = "Suchen…";
      allow_images = true;
      image_size = 28;
      insensitive = true;
      no_actions = true;
    };
  };
}
