{ lib, pkgs, ... }:
{
  # vesktop
  programs.vesktop.settings.hardwareVideoAcceleration = true;

  # ghostty
  programs.ghostty.package = pkgs.ghostty.overrideAttrs (old: {
    patches = (old.patches or [ ]) ++ [
      ../../../config/ghostty/patches/shader-idle.patch
      ../../../config/ghostty/patches/glslang-doc-unoptimized.patch
    ];
    doCheck = false;
  });

  # tuxcloud
  systemd.user.services.rclone-tuxcloud.Service.Restart = lib.mkForce "always";

  # voxtype
  services.voxtype.settings.whisper.model = "${pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.en.bin";
    hash = "sha256-oDd5yG3zMjB19eeWyyzlAp8A7Ihp7uP9+4l6/jbG0AI=";
  }}";
}
