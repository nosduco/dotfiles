{ lib, pkgs, ... }:
{
  # vesktop
  programs.vesktop.settings.hardwareVideoAcceleration = true;

  # tuxcloud
  systemd.user.services.rclone-tuxcloud.Service.Restart = lib.mkForce "always";

  # voxtype
  services.voxtype.settings.whisper.model = "${pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.en.bin";
    hash = "sha256-oDd5yG3zMjB19eeWyyzlAp8A7Ihp7uP9+4l6/jbG0AI=";
  }}";
}
