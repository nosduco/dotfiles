{
  colors,
  config,
  osConfig,
  pkgs,
  ...
}:
let
  voxtype = pkgs.voxtype-vulkan.overrideAttrs (old: {
    cargoBuildFeatures = old.cargoBuildFeatures ++ [ "osd-gtk4" ];
    nativeBuildInputs = old.nativeBuildInputs ++ [ pkgs.wrapGAppsHook4 ];
    buildInputs = old.buildInputs ++ [
      pkgs.gtk4
      pkgs.gtk4-layer-shell
    ];
    dontWrapGApps = true;
    postFixup = (old.postFixup or "") + ''
      wrapGApp $out/bin/voxtype-osd-gtk4
    '';
  });
  voice-todo = pkgs.writeShellApplication {
    name = "voice-todo";
    runtimeInputs = with pkgs; [
      coreutils
      curl
      jq
      libnotify
      voxtype
    ];
    runtimeEnv.PASSWORD_FILE = osConfig.sops.secrets.voice-password.path;
    text = builtins.readFile ./voice-todo.sh;
  };
in
{
  # voxtype
  services.voxtype = {
    enable = true;
    package = voxtype;
    environment.PATH = "/run/wrappers/bin:/etc/profiles/per-user/${config.home.username}/bin:/run/current-system/sw/bin";
    settings.hotkey.enabled = false;
    settings.audio = {
      max_duration_secs = 300;
      pause_media = true;
    };
    settings.output = {
      paste_keys = "shift+insert";
      notification.on_transcription = false;
      pre_output_command = "hyprctl dispatch 'hl.dsp.submap(\"voxtype_suppress\")'";
      post_output_command = "hyprctl dispatch 'hl.dsp.submap(\"reset\")'";
    };
    settings.osd = {
      position = "top-center";
      top_margin = 0.0;
    };
  };

  # voice to-do
  home.packages = [ voice-todo ];

  # osd
  xdg.configFile."omarchy/current/theme/colors.toml".source =
    (pkgs.formats.toml { }).generate "voxtype-colors"
      {
        background = colors.base;
        foreground = colors.text;
        accent = colors.accent;
        color1 = colors.red;
        color2 = colors.green;
        color3 = colors.yellow;
      };
}
