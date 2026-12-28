{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  sources = map (dir: "${config.home.homeDirectory}/${dir}") config.backup.sources;
  ignores = [
    # caches
    ".cache"
    "Cache"
    "Caches"
    "CacheStorage"
    "Code Cache"
    "DawnCache"
    "GPUCache"
    "GrShaderCache"
    "GraphiteDawnCache"
    "ShaderCache"
    # trash
    ".Trash-*"
    # dev
    "node_modules"
    "__pycache__"
    "*.pyc"
    ".venv"
    "venv"
    ".direnv"
    "target"
    ".gradle"
    ".next"
    ".turbo"
    # agents
    "shell_snapshots"
    # temp
    "*.swp"
    "*.part"
  ]
  ++ config.backup.ignores;
  policy = [
    "--keep-latest=10"
    "--keep-hourly=24"
    "--keep-daily=30"
    "--keep-weekly=12"
    "--keep-monthly=24"
    "--keep-annual=5"
    "--compression=zstd-fastest"
  ];
  target = "${config.home.username}@${osConfig.networking.hostName}";
  stamp = builtins.hashString "sha256" (
    builtins.toJSON [
      policy
      ignores
    ]
  );
  kopia-backup = pkgs.writeShellApplication {
    name = "kopia-backup";
    runtimeInputs = with pkgs; [
      coreutils
      kopia
      libnotify
      openssh
    ];
    text = ''
      state="''${XDG_STATE_HOME:-$HOME/.local/state}"
      last="$state/kopia-last-success"
      stale="$state/kopia-stale"
      mkdir -p "$state"
      if ! timeout 5 bash -c '</dev/tcp/tux-pve.nosnet/22' 2>/dev/null; then
        age=$(( $(date +%s) - $(stat -c %Y "$last" 2>/dev/null || echo 0) ))
        if [ "$age" -gt 259200 ] && [ ! -e "$stale" ]; then
          touch "$stale"
          notify-send -u critical -a System System "No backup in 3 days: can't reach server."
        fi
        exit 0
      fi
      rm -f "$stale"
      KOPIA_PASSWORD=$(cat ${osConfig.sops.secrets.kopia-password.path})
      export KOPIA_PASSWORD
      repo() {
        kopia repository "$1" sftp --host tux-pve.nosnet --username kopia \
          --path /tank/data/backups/endpoints/${osConfig.networking.hostName} \
          --external --ssh-command ssh
      }
      kopia repository status >/dev/null 2>&1 || repo connect || repo create
      if [ "$(cat "$state/kopia-policy" 2>/dev/null)" != ${stamp} ]; then
        kopia policy set ${target} ${lib.escapeShellArgs policy} --clear-ignore
        kopia policy set ${target} ${lib.escapeShellArgs (map (p: "--add-ignore=${p}") ignores)}
        echo ${stamp} > "$state/kopia-policy"
      fi
      present=()
      for source in ${lib.escapeShellArgs sources}; do
        if [ -e "$source" ]; then present+=("$source"); fi
      done
      kopia snapshot create "''${present[@]}"
      touch "$last"
    '';
  };
in
{
  options.backup = {
    sources = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      description = "Home-relative directories kopia snapshots.";
    };
    ignores = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      description = "Extra kopia ignore patterns for this host.";
    };
  };

  config = {
    # kopia
    backup.sources = [
      ".claude"
      ".config"
      ".gnupg"
      ".ssh"
      "desktop"
      "documents"
      "music"
      "notes"
      "pictures"
      "projects"
      "videos"
      "work"
    ];
    home.file.".claude/.kopiaignore".text = ''
      *
      !/CLAUDE.md
      !/RTK.md
      !/settings.json
      !/commands/
      !/commands/**
      !/hooks/
      !/hooks/**
      !/spec/
      !/spec/**
      !/plans/
      !/plans/**
      !/projects/
      !/projects/*/
      !/projects/*/memory/
      !/projects/*/memory/**
      !/plugins/
      !/plugins/claude-hud/
      !/plugins/claude-hud/config.json
    '';
    home.packages = with pkgs; [
      kopia
      kopia-ui
    ];
    systemd.user.services.kopia = {
      Unit = {
        Description = "kopia snapshots";
        OnFailure = [ "kopia-failed.service" ];
      };
      Service = {
        Type = "oneshot";
        ExecStart = lib.getExe kopia-backup;
        Nice = 19;
        IOSchedulingClass = "idle";
      };
    };
    systemd.user.timers.kopia = {
      Unit.Description = "kopia snapshots";
      Timer = {
        OnCalendar = "0/3:00";
        Persistent = true;
        RandomizedDelaySec = "5min";
      };
      Install.WantedBy = [ "timers.target" ];
    };

    # alerts
    systemd.user.services.kopia-failed = {
      Unit.Description = "kopia failure alert";
      Service = {
        Type = "oneshot";
        ExecStart = ''${pkgs.libnotify}/bin/notify-send -u critical -a System System "Backup failed. journalctl --user -u kopia"'';
      };
    };
  };
}
