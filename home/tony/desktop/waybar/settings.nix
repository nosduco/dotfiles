{
  colors,
  flatIcon,
  icon,
  iconTheme,
}:
{
  bluetooth = {
    format = flatIcon "󰂯";
    format-connected = flatIcon "󰂱";
    format-disabled = flatIcon "󰂲";
    format-no-controller = "";
    format-off = flatIcon "󰂲";
    on-click = "ghostty --title=bluetui -e bluetui";
    tooltip-format = "{status}";
    tooltip-format-connected = "{num_connections} connected";
  };
  clock = {
    actions = {
      on-click-right = "mode";
      on-scroll-down = "shift_down";
      on-scroll-up = "shift_up";
    };
    calendar = {
      format = {
        days = "<span color='${colors.flamingo}'><b>{}</b></span>";
        months = "<span color='${colors.rosewater}'><b>{}</b></span>";
        today = "<span color='${colors.accent}'><b><u>{}</u></b></span>";
        weekdays = "<span color='${colors.yellow}'><b>{}</b></span>";
      };
      mode-mon-col = 3;
      on-scroll = 1;
    };
    on-click = "xdg-open https://calendar.google.com";
    tooltip-format = "<tt><small>{calendar}</small></tt>";
  };
  "custom/caffeine" = {
    exec = "waybar-caffeine status";
    format = "{icon}";
    format-icons = {
      activated = icon "󰅶";
      deactivated = icon "󰾫";
    };
    interval = 5;
    on-click = "waybar-caffeine toggle";
    return-type = "json";
    signal = 8;
  };
  "custom/nightlight" = {
    exec = "waybar-nightlight status";
    format = "{icon}";
    format-icons = {
      on = icon "󰖔";
      off = icon "󰖙";
    };
    interval = "once";
    on-click = "waybar-nightlight toggle";
    return-type = "json";
    signal = 9;
  };
  "custom/recording" = {
    exec = "record status";
    format = "{icon}";
    format-icons = {
      recording = icon "󰑋";
      replay = icon "󰑙";
    };
    interval = "once";
    on-click = "record stop";
    return-type = "json";
    signal = 10;
  };
  "custom/dunst" = {
    format = "{icon}{text}";
    format-icons = {
      on = icon "󰂚";
      paused = icon "󰂛";
      waiting = icon "󰅸";
    };
    on-click = "dunstctl set-paused toggle";
    restart-interval = 5;
    return-type = "json";
  };
  "custom/expand-icon" = {
    format = icon "󰅁";
    tooltip = false;
  };
  "custom/weather" = {
    interval = 1800;
    return-type = "json";
  };
  "group/tray" = {
    drawer.transition-duration = 600;
    modules = [
      "custom/expand-icon"
      "tray"
    ];
    orientation = "inherit";
  };
  height = 32;
  "hyprland/workspaces" = {
    format = "{icon}";
    format-icons = {
      active = "";
      default = "";
    };
    on-click = "activate";
    persistent-only = true;
    persistent-workspaces = {
      "1" = [ ];
      "2" = [ ];
      "3" = [ ];
      "4" = [ ];
    };
  };
  layer = "top";
  margin-left = 9;
  margin-right = 9;
  modules-center = [ "wlr/taskbar" ];
  modules-left = [ "hyprland/workspaces" ];
  network = {
    format-disconnected = "Disconnected";
    format-ethernet = flatIcon "󰈀";
    format-wifi = flatIcon "󰖩";
    tooltip-format = "{gwaddr} via {ifname}";
  };
  spacing = 8;
  tray.spacing = 8;
  "wlr/taskbar" = {
    all-outputs = true;
    icon-size = 24;
    icon-theme = iconTheme;
    on-click = "activate";
    on-click-middle = "close";
  };
  pulseaudio = {
    format = "{icon}{format_source}";
    format-icons = {
      headphone = icon "󰋋";
      default = [
        (icon "󰕿")
        (icon "󰖀")
        (icon "󰕾")
      ];
    };
    format-muted = "${icon "󰝟"}{format_source}";
    format-source = "";
    format-source-muted = " ${icon "󰍭"}";
    on-click = "ghostty --title=wiremix -e wiremix";
    on-click-right = "helvum";
    tooltip-format = "{desc}: {volume}%";
  };
}
