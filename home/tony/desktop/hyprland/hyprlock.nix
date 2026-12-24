{
  # hyprlock
  catppuccin.hyprlock.useDefaultConfig = false;
  programs.hyprlock = {
    enable = true;
    package = null;
    settings = {
      background = {
        path = "screenshot";
        color = "$base";
        blur_passes = 2;
        blur_size = 7;
        contrast = 0.8172;
      };
      input-field = {
        size = "250, 50";
        outline_thickness = 2;
        inner_color = "rgba(0, 0, 0, 0.0)";
        dots_size = 0.33;
        dots_spacing = 0.15;
        dots_center = false;
        placeholder_text = "<i>Be careful...</i>";
        fail_text = "<i>WRONG! GTFO!<b>($ATTEMPTS)</b></i>";
        outer_color = "$accent $yellow 45deg";
        check_color = "$sky $sapphire 120deg";
        fail_color = "$red $maroon 40deg";
        font_color = "$overlay2";
        fade_timeout = 4000;
        rounding = 10;
        position = "0, -10";
      };
      label = {
        text = "tony, is that you?";
        color = "$text";
        font_size = 25;
        font_family = "sans-serif";
        position = "0, 80";
      };
    };
  };
}
