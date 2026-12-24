{
  config,
  lib,
  osConfig,
  ...
}:
let
  folders = {
    claude = {
      id = "avn4n-hgs9p";
      label = "Claude";
      dir = ".claude";
      fsWatcherDelayS = 3600;
    };
    edge-cli = {
      id = "edge-cli";
      label = "edge-cli";
      dir = ".edge-cli";
    };
    edge-workspaces = {
      id = "zxv4y-jwfyp";
      label = "edge-workspaces";
      dir = "work/workspaces";
    };
    prusaslicer = {
      id = "prusaslicer";
      label = "PrusaSlicer";
      dir = ".config/PrusaSlicer";
    };
  }
  // lib.optionalAttrs osConfig.programs.hyprland.enable {
    wallpapers = {
      id = "wallpapers";
      label = "Wallpapers";
      dir = "pictures/wallpapers";
    };
  }
  // lib.optionalAttrs osConfig.programs.steam.enable {
    wow = {
      id = "wow";
      label = "WoW";
      dir = "games/battlenet/pfx/drive_c/Program Files (x86)/World of Warcraft/_forever_";
    };
  };
  ignore = name: ./ignores + "/${name}.stignore";
  ignored = lib.filterAttrs (name: _: builtins.pathExists (ignore name)) folders;
in
{
  # syncthing
  services.syncthing = {
    enable = true;
    cert = osConfig.sops.secrets.syncthing-cert.path;
    key = osConfig.sops.secrets.syncthing-key.path;
    settings = {
      devices.tux-hub = {
        id = "LI4KBIR-NDK6NQ2-PHOIWNF-JHSRWZ3-TLZJLMM-PA4CUSJ-IBLU3IN-3C5SUQL";
        addresses = [ "tcp://10.8.40.11:22000" ];
      };
      folders = lib.mapAttrs (_: f: {
        inherit (f) id label;
        path = "${config.home.homeDirectory}/${f.dir}";
        fsWatcherDelayS = f.fsWatcherDelayS or 10;
        # Reflinks the unchanged blocks; the default writes the whole file again on each change.
        copyRangeMethod = "copy_file_range";
        devices = [ "tux-hub" ];
        versioning = {
          type = "trashcan";
          params.cleanoutDays = "7";
        };
      }) folders;
      options = {
        globalAnnounceEnabled = false;
        relaysEnabled = false;
        urAccepted = -1;
      };
    };
  };

  # ignores
  home.file = lib.mapAttrs' (
    name: f: lib.nameValuePair "${f.dir}/.stignore" { source = ignore name; }
  ) ignored;
  systemd.user.services.syncthing.Unit.X-Restart-Triggers = lib.mapAttrsToList (
    name: _: "${ignore name}"
  ) ignored;
}
