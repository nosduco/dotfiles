{ config, pkgs, ... }:
{
  # hyprland
  host.monitors = import ./monitors.nix;
  wayland.windowManager.hyprland.extraLuaFiles = {
    host = ./host.lua;
    session = {
      content = ./session.lua;
      autoLoad = false;
    };
  };

  # primary monitor
  home.packages = [ pkgs.xrandr ];

  # night light
  services.gammastep = {
    latitude = 39.962;
    longitude = -82.996;
  };

  # env
  xdg.configFile."uwsm/env-hyprland".text = "export AQ_DRM_DEVICES=/dev/dri/rtx4090";
  home.sessionVariables = {
    LIBVA_DRIVER_NAME = "nvidia";
    MOZ_DISABLE_RDD_SANDBOX = "1";
    CUDA_DISABLE_PERF_BOOST = "1";
    __GLX_VENDOR_LIBRARY_NAME = "nvidia";
    __GL_GSYNC_ALLOWED = "1";
    __GL_VRR_ALLOWED = "1";
    PROTON_ENABLE_NGX_UPDATER = "1";
  };

  # hyprlock
  programs.hyprlock.settings = {
    input-field.monitor = config.host.monitors.main;
    label.monitor = config.host.monitors.main;
  };
}
