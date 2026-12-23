{
  config,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../common/core
    ../common/optional/comin.nix
    ../common/optional/dev.nix
    ../common/optional/network.nix
    ../common/optional/work.nix
    ./disko.nix
    ./hardware-configuration.nix
  ];

  networking.hostName = "daemon";
  home-manager.users.tony = ../../home/tony/daemon;

  # tailscale
  services.tailscale.extraSetFlags = lib.mkForce [ "--ssh" ];

  # lan
  networking.firewall.interfaces.ens18.allowedTCPPorts = [
    22
    config.services.comin.exporter.port
    config.services.prometheus.exporters.node.port
  ];

  boot.tmp.cleanOnBoot = lib.mkForce false;
  networking.networkmanager.logLevel = "INFO";

  # docker
  virtualisation.docker.enable = lib.mkForce false;
  virtualisation.docker.rootless = {
    enable = true;
    setSocketVariable = true;
  };
  systemd.user.services.docker-cleanup = {
    description = "Prune unused docker images and build cache";
    after = [ "docker.service" ];
    environment.DOCKER_HOST = "unix://%t/docker.sock";
    path = [ config.virtualisation.docker.rootless.package ];
    script = ''
      docker image prune -a -f --filter until=48h
      docker builder prune -f --filter until=48h
    '';
    startAt = "daily";
  };

  # auth logs
  services.rsyslogd = {
    enable = true;
    defaultConfig = "";
    extraConfig = ''
      if $syslogfacility-text == "auth" or $syslogfacility-text == "authpriv" then {
        action(type="omfwd" target="10.8.40.14" port="514" protocol="tcp" template="RSYSLOG_SyslogProtocol23Format" TCP_Framing="octet-counted" KeepAlive="on" queue.type="LinkedList" queue.size="10000" action.resumeRetryCount="-1")
      }
    '';
  };
  systemd.services.auth-log-heartbeat = {
    startAt = "hourly";
    serviceConfig.ExecStart = "${pkgs.util-linux}/bin/logger -p auth.info -t auth-heartbeat ok";
  };

  # node exporter
  services.prometheus.exporters.node = {
    enable = true;
    enabledCollectors = [
      "systemd"
      "meminfo"
      "pressure"
      "filesystem"
    ];
    extraFlags = [
      "--collector.disable-defaults"
      "--collector.filesystem.mount-points-exclude=^/(dev|home|nix|proc|run|sys|tmp|var)"
    ];
  };

  # backup
  fileSystems."/backup" = {
    device = "/dev/disk/by-id/scsi-0QEMU_QEMU_HARDDISK_drive-scsi1";
    fsType = "ext4";
    autoFormat = true;
    options = [
      "noatime"
      "nofail"
    ];
  };
  systemd.services.work-backup = {
    startAt = "0/3:00";
    unitConfig.RequiresMountsFor = "/backup";
    serviceConfig = {
      Type = "oneshot";
      User = "tony";
      WorkingDirectory = config.users.users.tony.home;
      ExecStartPre = "+${pkgs.coreutils}/bin/install -d -o tony -g ${config.users.users.tony.group} -m 700 /backup/tony";
      ExecStart = lib.escapeShellArgs [
        (lib.getExe pkgs.rsync)
        "--archive"
        "--delete"
        "--delete-excluded"
        "--filter=+ repos/"
        "--filter=+ docs/platform/"
        "--filter=+ .claude/"
        "--filter=+ .claude/worktrees/"
        "--filter=- .claude/*"
        "--filter=:- .gitignore"
        "work"
        "projects"
        ".dotfiles"
        "/backup/tony/"
      ];
      SuccessExitStatus = 24;
      Nice = 19;
      IOSchedulingClass = "idle";
    };
  };
  systemd.timers.work-backup.timerConfig = {
    Persistent = true;
    RandomizedDelaySec = "5min";
  };

  # off-site backup
  sops.secrets.kopia-offsite-env = { };
  systemd.services.work-backup-offsite = {
    startAt = "05:30";
    after = [ "work-backup.service" ];
    unitConfig.RequiresMountsFor = "/backup";
    path = [ pkgs.kopia ];
    environment = {
      KOPIA_CONFIG_PATH = "/var/lib/kopia/repository.config";
      KOPIA_CACHE_DIRECTORY = "/var/cache/kopia";
      KOPIA_CHECK_FOR_UPDATES = "false";
    };
    serviceConfig = {
      Type = "oneshot";
      EnvironmentFile = config.sops.secrets.kopia-offsite-env.path;
      StateDirectory = "kopia";
      CacheDirectory = "kopia";
      TimeoutStartSec = "3h";
      Nice = 19;
      IOSchedulingClass = "idle";
    };
    script = ''
      repo=(--bucket=tuxcloud-daemon-backup --endpoint=s3.us-west-000.backblazeb2.com)
      if ! kopia repository status >/dev/null 2>&1 && ! kopia repository connect s3 "''${repo[@]}"; then
        kopia repository create s3 "''${repo[@]}" --retention-mode=GOVERNANCE --retention-period=720h
        kopia maintenance set --extend-object-locks=true
        kopia policy set --global --compression=zstd-fastest --keep-latest=5 --keep-hourly=0 --keep-daily=30 --keep-weekly=8 --keep-monthly=12 --keep-annual=0
      fi
      kopia snapshot create /backup/tony
    '';
  };
  systemd.timers.work-backup-offsite.timerConfig.Persistent = true;

  # qemu
  services.qemuGuest.enable = true;

  # earlyoom
  services.earlyoom = {
    enable = true;
    extraArgs = [
      "--ignore"
      "^(herdr|[.]claude-wrapped|codex|[.]?pi(-wrapped)?)$"
    ];
  };

  # coredumps: agent tooling crash-loops (tsserver heap OOM) wrote ~250 MB cores nobody reads
  systemd.coredump.settings.Coredump.Storage = "none";

  # zram
  zramSwap.memoryPercent = 100;

  # sysrq
  boot.kernel.sysctl."kernel.sysrq" = 80;

  # linger
  users.users.tony.linger = true;

  # ovis
  systemd.services.tailscale-serve-ovis = {
    after = [
      "tailscale-online.target"
      "tailscaled-set.service"
    ];
    wants = [ "tailscale-online.target" ];
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${lib.getExe config.services.tailscale.package} serve --bg --https=443 http://127.0.0.1:7317";
    };
  };
}
