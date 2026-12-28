{ pkgs, ... }:
{
  # ghostty
  home.sessionVariables.TERMINAL = "ghostty";
  programs.ghostty = {
    enable = true;
    package = pkgs.ghostty.overrideAttrs (old: {
      patches = (old.patches or [ ]) ++ [
        ../../../config/ghostty/patches/shader-idle.patch
        ../../../config/ghostty/patches/glslang-doc-unoptimized.patch
      ];
      doCheck = false;
    });
    settings = {
      font-family = "JetBrains Mono";
      font-size = 10;
      cursor-style = "underline";
      background-opacity = "0.7";
      background-blur = true;
      command = "tmux new-session";
      window-decoration = false;
      window-padding-x = 8;
      window-padding-y = 4;
      app-notifications = "no-clipboard-copy";
      shell-integration = "fish";
      shell-integration-features = "no-cursor";
      custom-shader = "${../../../config/ghostty/shaders/cursor_smear_fade_gsls.gsls}";
      keybind = [ "shift+enter=csi:13;2u" ];
    };
  };
}
