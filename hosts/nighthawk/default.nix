{ pkgs, ... }:
{
  imports = [
    ../common/optional/desktop.nix
    ../common/optional/dev.nix
    ../common/optional/gaming.nix
    ../common/optional/printing.nix
    ../common/optional/secureboot.nix
    ./audio.nix
    ./disko.nix
    ./dualsense.nix
    ./hardware-configuration.nix
    ./hardware.nix
  ];

  networking.hostName = "nighthawk";
  home-manager.users.tony = ../../home/tony/nighthawk;

  # tailscale
  services.tailscale.extraSetFlags = [ "--accept-dns=false" ];

  # dns
  services.resolved.settings.Resolve = {
    DNS = [ "10.8.8.1" ];
    Domains = [
      "~nosnet"
      "~tuxcloud.xyz"
    ];
  };

  # stream deck
  programs.streamcontroller = {
    enable = true;
    package = pkgs.streamcontroller.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace src/backend/WindowGrabber/Integrations/Hyprland.py \
          --replace-warn "time.sleep(0.2)" "time.sleep(10)"
      '';
    });
  };

  # esp32 usb serial flashing
  users.users.tony.extraGroups = [ "dialout" ];

  # udev
  services.udev.packages = [
    pkgs.oversteer
    pkgs.xr-hardware
  ];

  # ollama
  services.ollama = {
    enable = true;
    package = pkgs.ollama-cuda;
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "65536";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_KEEP_ALIVE = "2h";
    };
  };
}
