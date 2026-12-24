{
  colors,
  config,
  pkgs,
  ...
}:
{
  # dunst
  home.packages = [ pkgs.libnotify ];
  catppuccin.dunst.enable = false;
  services.dunst = {
    enable = true;
    iconTheme = config.gtk.iconTheme;
    settings = {
      global = {
        font = "sans-serif 10";
        monitor = config.host.monitors.main;
        show_age_threshold = -1;
        width = 320;
        height = "(0, 500)";
        origin = "bottom-right";
        offset = "(10, 12)";
        progress_bar_height = 14;
        frame_width = 2;
        frame_color = colors.accent;
        background = colors.base;
        foreground = colors.text;
        highlight = colors.accent;
        show_indicators = false;
        line_height = 8;
        separator_height = 3;
        padding = 16;
        horizontal_padding = 12;
        text_icon_padding = 16;
        max_icon_size = 48;
        corner_radius = 10;
      };
      ntfy_image = {
        category = "ntfy.image";
        icon_position = "top";
        max_icon_size = 292;
      };
    };
  };
}
