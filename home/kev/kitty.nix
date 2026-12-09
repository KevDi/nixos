{ pkgs, ... }:

let
  c = import ./palette.nix;
in
{
  programs.kitty = {
    enable = true;
    font = {
      name = "Hack Nerd Font";
      size = 11;
    };
    settings = {
      confirm_os_window_close = 0;
      window_padding_width = 10;
      background_opacity = "0.85";
      cursor_shape = "beam";
      cursor_blink_interval = 0;
      scrollback_lines = 10000;
      enable_audio_bell = false;

      # Tab-Leiste im Powerline-Stil
      tab_bar_style = "powerline";
      tab_powerline_style = "round";
      tab_bar_min_tabs = 2;
      active_tab_background = "#${c.blue}";
      active_tab_foreground = "#${c.bgDark}";
      inactive_tab_background = "#${c.surface}";
      inactive_tab_foreground = "#${c.muted}";

      # Tokyo Night
      background = "#${c.bg}";
      foreground = "#${c.fg}";
      selection_background = "#${c.overlay}";
      selection_foreground = "#${c.fg}";
      cursor = "#${c.fg}";
      url_color = "#${c.cyan}";
      active_border_color = "#${c.magenta}";
      inactive_border_color = "#${c.overlay}";

      color0 = "#15161e";  color8 = "#414868";
      color1 = "#${c.red}";    color9 = "#${c.red}";
      color2 = "#${c.green}";  color10 = "#${c.green}";
      color3 = "#${c.yellow}"; color11 = "#${c.yellow}";
      color4 = "#${c.blue}";   color12 = "#${c.blue}";
      color5 = "#${c.magenta}"; color13 = "#${c.magenta}";
      color6 = "#${c.cyan}";   color14 = "#${c.cyan}";
      color7 = "#a9b1d6";  color15 = "#${c.fg}";
    };
  };
}
