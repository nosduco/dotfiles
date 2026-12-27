{
  config,
  lib,
  pkgs,
  ...
}:
let
  keychron = pkgs.writeTextDir "lib/udev/rules.d/70-keychron.rules" ''
    KERNEL=="hidraw*", ATTRS{idVendor}=="3434", TAG+="uaccess"
  '';
  livesync = {
    couchDB_URI = "https://obsidian.tuxcloud.xyz";
    couchDB_DBNAME = "obsidian";
    isConfigured = true;
    liveSync = true;
    syncOnStart = true;
    syncOnSave = true;
    syncOnFileOpen = true;
    encrypt = true;
    E2EEAlgorithm = "v2";
    usePathObfuscation = true;
    encryptInternalMetadata = true;
    idDerivationVersion = 0;
    handleFilenameCaseSensitive = false;
    useDynamicIterationCount = false;
    hashAlg = "xxhash64";
    chunkSplitterVersion = "v3-rabin-karp";
    customChunkSize = 60;
    minimumChunkSize = 20;
    enableCompression = false;
    useEden = false;
    usePluginSync = true;
    usePluginSyncV2 = true;
    deviceAndVaultName = config.networking.hostName;
  };
in
{
  # hyprland
  programs.hyprland.enable = true;
  programs.hyprland.withUWSM = true;
  environment.sessionVariables.NIXOS_OZONE_WL = "1";

  # hyprlock
  programs.hyprlock = {
    enable = true;
    package =
      if lib.versionOlder "0.9.7" pkgs.hyprlock.version then
        lib.warn "hyprlock ${pkgs.hyprlock.version} has the buffer fix: drop the patch" pkgs.hyprlock
      else
        pkgs.hyprlock.overrideAttrs (old: {
          patches = (old.patches or [ ]) ++ [
            (pkgs.fetchpatch {
              url = "https://github.com/hyprwm/hyprlock/commit/69dc06ac0e04c75a95b1ffdf71992bfb03663c3f.patch";
              hash = "sha256-8rv4kKGonK6L/h+sv2tiyWv0BvN/6sfUx/21I9txXlg=";
            })
          ];
        });
  };

  # portals
  xdg.portal = {
    extraPortals = [ pkgs.xdg-desktop-portal-termfilechooser ];
    config.hyprland = {
      default = [
        "hyprland"
        "gtk"
      ];
      "org.freedesktop.impl.portal.FileChooser" = [ "termfilechooser" ];
      "org.freedesktop.impl.portal.Secret" = [ "gnome-keyring" ];
    };
  };

  # files
  services.gvfs.enable = true;

  # speech
  services.speechd.enable = false;

  # recording
  programs.gpu-screen-recorder.enable = true;

  # debug symbols
  services.nixseparatedebuginfod2.enable = true;

  # ledger
  hardware.ledger.enable = true;

  # firmware
  services.fwupd.enable = true;

  # bluetooth
  hardware.bluetooth.enable = true;

  # logitech
  programs.solaar = {
    enable = true;
    userService.enable = true;
  };

  # calendar
  services.gnome.evolution-data-server.enable = true;
  services.gnome.gnome-online-accounts.enable = true;
  environment.systemPackages = [ pkgs.gnome-online-accounts-gtk ];

  # swayosd
  systemd.packages = [ pkgs.swayosd ];
  systemd.services.swayosd-libinput-backend.wantedBy = [ "graphical.target" ];
  services.dbus.packages = [ pkgs.swayosd ];

  # udev
  services.udev.packages = [
    pkgs.swayosd
    keychron
  ];

  # keyring
  services.gnome.gnome-keyring.enable = true;
  programs.seahorse.enable = true;
  programs.ssh.enableAskPassword = true;
  environment.sessionVariables.SSH_ASKPASS_REQUIRE = "prefer";

  # greeter
  services.greetd = {
    enable = true;
    useTextGreeter = true;
    settings.default_session.command = "${lib.getExe' pkgs.tuigreet "tuigreet"} --time --remember --cmd 'uwsm start -e -D Hyprland hyprland.desktop'";
  };

  # boot menu
  boot.loader.timeout = 1;

  # btrfs
  systemd.services."btrfs-scrub@".unitConfig.OnFailure = [ "btrfs-scrub-failed.service" ];
  systemd.services.btrfs-scrub-failed = {
    serviceConfig.Type = "oneshot";
    script = ''
      ${config.systemd.package}/bin/systemd-run --user --machine=tony@ --quiet \
        ${pkgs.libnotify}/bin/notify-send -u critical -a System System "btrfs scrub found errors. journalctl -u 'btrfs-scrub@*'"
    '';
  };

  # smartd
  services.smartd = {
    enable = true;
    notifications.systembus-notify.enable = true;
  };

  # backup
  sops.secrets.kopia-password = {
    owner = "tony";
    key = "kopia-password-${config.networking.hostName}";
  };

  # tuxcloud
  sops.secrets.rclone-tuxcloud.owner = "tony";

  # ntfy
  sops.secrets.ntfy-token.owner = "tony";

  # voice to-do
  sops.secrets.voice-password.owner = "tony";

  # obsidian livesync
  sops.secrets = {
    livesync-user = { };
    livesync-password = { };
    livesync-passphrase = { };
  };
  sops.templates."obsidian-livesync.json" = {
    owner = "tony";
    content = builtins.toJSON (
      livesync
      // {
        couchDB_USER = config.sops.placeholder.livesync-user;
        couchDB_PASSWORD = config.sops.placeholder.livesync-password;
        passphrase = config.sops.placeholder.livesync-passphrase;
      }
    );
  };

  # virtualization
  virtualisation.vmVariant = {
    boot.resumeDevice = lib.mkForce "";
    boot.initrd.kernelModules = lib.mkForce [ ];
    sops.templates."obsidian-livesync.json".content = lib.mkForce (
      builtins.toJSON (
        livesync
        // {
          couchDB_URI = "http://127.0.0.1:9";
          couchDB_USER = "vm";
          couchDB_PASSWORD = "vm";
          passphrase = "vm";
        }
      )
    );
    virtualisation = {
      memorySize = 4096;
      diskSize = 8192;
      cores = 4;
      qemu.options = [ "-vga none -device virtio-gpu-pci" ];
      forwardPorts = [
        {
          from = "host";
          host.port = 2222;
          guest.port = 22;
        }
      ];
      sharedDirectories.dotfiles = {
        source = config.programs.nh.flake;
        target = config.programs.nh.flake;
        writable = true;
      };
    };
    services.openssh = {
      enable = true;
      openFirewall = lib.mkForce true;
      settings.PasswordAuthentication = lib.mkForce true;
    };
    environment.systemPackages = [ pkgs.kitty ];
    home-manager.users.tony.xdg.configFile."uwsm/env-hyprland".text = lib.mkForce "";
    home-manager.sharedModules = [
      {
        host.vm = true;
        services.syncthing.settings.devices.tux-hub.paused = true;
        systemd.user.timers.kopia.Install.WantedBy = lib.mkForce [ ];
      }
    ];
  };
}
