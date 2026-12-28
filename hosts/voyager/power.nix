{
  config,
  lib,
  pkgs,
  ...
}:
let
  voyager-power = pkgs.writeShellApplication {
    name = "voyager-power";
    runtimeInputs = with pkgs; [
      coreutils
      power-profiles-daemon
      systemd
      util-linux
    ];
    text = ''
      online=$(cat /sys/class/power_supply/A*/online 2>/dev/null | head -1)
      [ -z "$online" ] && exit 0
      if [ "$online" = 1 ]; then mode=ac profile=balanced gpu=auto panel=0; else mode=battery profile=power-saver gpu=low panel=1; fi

      busctl --system call net.hadess.PowerProfiles /net/hadess/PowerProfiles \
        org.freedesktop.DBus.Properties Set ssv net.hadess.PowerProfiles ActiveProfile s "$profile" \
        >/dev/null 2>&1 || true

      for d in /sys/class/drm/card*/device; do
        [ -f "$d/power_dpm_force_performance_level" ] && echo "$gpu" > "$d/power_dpm_force_performance_level" 2>/dev/null || true
      done
      for f in /sys/class/drm/card*-eDP-*/amdgpu/panel_power_savings; do
        [ -f "$f" ] && [ "$(cat "$f")" != "$panel" ] && echo "$panel" > "$f" 2>/dev/null || true
      done
      for f in /sys/class/nvme/nvme*/device/power/control; do
        [ -w "$f" ] && echo auto > "$f" 2>/dev/null || true
      done
      for d in /sys/bus/pci/devices/*/; do
        if [ "$(cat "$d/vendor")" = 0x14c3 ] && [ "$(cat "$d/device")" = 0x7922 ]; then
          echo auto > "$d/power/control" 2>/dev/null || true
        fi
      done

      logger -t voyager-power "applied $mode: PPD=$(powerprofilesctl get 2>/dev/null) GPU=$gpu panel=$(cat /sys/class/drm/card*-eDP-*/amdgpu/panel_power_savings 2>/dev/null || echo none)"
    '';
  };
  hibernate-pending = "/run/voyager-hibernate.pending";
  deferred-hibernate = pkgs.writeShellApplication {
    name = "voyager-deferred-hibernate";
    runtimeInputs = with pkgs; [
      coreutils
      gnugrep
      systemd
      util-linux
    ];
    text = ''
      floor=30
      per_percent=1800
      min=900
      max=7200
      slack=60
      rtc=/sys/class/rtc/rtc0/wakealarm
      stamp=/run/voyager-deferred-hibernate.deadline

      log() { logger -t voyager-hibernate "$1"; }
      battery() {
        local bat=/sys/class/power_supply/BAT0
        echo "battery $(cat $bat/capacity 2>/dev/null)%, $(($(cat $bat/energy_now 2>/dev/null || echo 0) / 1000)) mWh"
      }
      on_battery() { [ "$(cat /sys/class/power_supply/A*/online 2>/dev/null | head -1)" = 0 ]; }
      lid_open() { grep -qi open /proc/acpi/button/lid/*/state 2>/dev/null; }
      arm_rtc() {
        local when="$1" now
        now=$(date +%s)
        [ "$when" -lt "$((now + 30))" ] && when=$((now + 30))
        echo 0 > "$rtc" 2>/dev/null || true
        echo "$when" > "$rtc" 2>/dev/null || true
      }
      release_cloud() {
        local id conn
        grep -q '^frozen 0' /sys/fs/cgroup/user.slice/cgroup.events 2>/dev/null || return 0
        for id in $(findmnt -rn -t fuse.rclone -o MAJ:MIN); do
          conn=/sys/fs/fuse/connections/''${id#*:}
          if [ "$(cat "$conn/waiting" 2>/dev/null || echo 0)" -gt 0 ]; then
            echo 1 > "$conn/abort"
            log "cloud mount blocks sleep, connection aborted"
          fi
        done
      }
      due() {
        local left
        left=$(($1 - $(date +%s)))
        on_battery || return 1
        if lid_open; then
          [ "$left" -le 0 ] && [ "$left" -ge "-$slack" ]
        else
          [ "$left" -le "$slack" ] || [ "$(cat /sys/class/power_supply/BAT0/capacity)" -le "$floor" ]
        fi
      }

      case "$1" in
        pre)
          release_cloud
          log "$2 start: $(battery)"
          { [ "$2" = suspend ] && on_battery; } || exit 0
          now=$(date +%s)
          deadline=$(cat "$stamp" 2>/dev/null || echo 0)
          if [ "$deadline" -eq 0 ] || [ "$now" -gt "$((deadline + 120))" ]; then
            capacity=$(cat /sys/class/power_supply/BAT0/capacity)
            delay=$(((capacity - floor) * per_percent))
            [ "$delay" -lt "$min" ] && delay=$min
            [ "$delay" -gt "$max" ] && delay=$max
            deadline=$((now + delay))
            echo "$deadline" > "$stamp"
            log "hibernating in ''${delay}s unless woken or on AC"
          fi
          arm_rtc "$deadline"
          ;;
        post)
          log "$2 end: $(battery), hardware sleep $(($(cat /sys/power/suspend_stats/last_hw_sleep 2>/dev/null || echo 0) / 1000000))s"
          { [ "$2" = suspend ] && [ -e "$stamp" ]; } || exit 0
          if due "$(cat "$stamp")"; then
            touch ${hibernate-pending}
            log "deadline or battery floor reached, hibernating"
            systemctl start --no-block voyager-hibernate.service || rm -f ${hibernate-pending}
          elif on_battery && ! lid_open; then
            exit 0
          fi
          rm -f "$stamp"
          echo 0 > "$rtc" 2>/dev/null || true
          ;;
      esac
    '';
  };
in
{
  # scheduler
  services.system76-scheduler.enable = true;
  environment.etc."system76-scheduler/config.kdl".source = lib.mkForce (
    pkgs.runCommand "config.kdl" { } ''
      sed 's/execsnoop true/execsnoop false/' ${config.services.system76-scheduler.package}/data/config.kdl > $out
    ''
  );

  # profiles
  services.power-profiles-daemon.enable = true;
  systemd.services.voyager-power = {
    description = "Apply voyager AC/battery power state";
    after = [ "power-profiles-daemon.service" ];
    wants = [ "power-profiles-daemon.service" ];
    wantedBy = [ "graphical.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = lib.getExe voyager-power;
    };
  };

  # runtime pm
  boot.kernelParams = [ "8250.nr_uarts=0" ];
  boot.extraModprobeConfig = "options snd_hda_intel power_save=1 power_save_controller=Y";
  systemd.tmpfiles.rules = [ "w- /sys/module/pcie_aspm/parameters/policy - - - - powersave" ];

  # hibernate
  environment.etc."systemd/system-sleep/voyager-deferred-hibernate".source =
    lib.getExe deferred-hibernate;
  systemd.services.voyager-hibernate = {
    description = "Hibernate at the suspend deadline";
    serviceConfig = {
      Type = "oneshot";
      ExecStopPost = "${pkgs.coreutils}/bin/rm -f ${hibernate-pending}";
    };
    script = ''
      for _ in {1..30}; do
        systemctl hibernate && exit 0
        sleep 1
      done
      exit 1
    '';
  };
  systemd.services.systemd-suspend = {
    overrideStrategy = "asDropin";
    unitConfig.ConditionPathExists = "!${hibernate-pending}";
  };

  # battery
  services.upower.enable = true;

  # power key
  services.logind.settings.Login.HandlePowerKey = "ignore";

  # updates on battery
  systemd.services.comin-power = {
    after = [ "comin.service" ];
    wantedBy = [ "comin.service" ];
    path = [
      config.services.comin.package
      config.systemd.package
    ];
    serviceConfig.Type = "oneshot";
    script = ''
      until comin status >/dev/null 2>&1; do sleep 2; done
      comin suspend || true
      if systemd-ac-power; then comin resume; fi
    '';
  };

  # udev
  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ATTR{type}=="Mains", RUN+="${config.systemd.package}/bin/systemctl start --no-block voyager-power.service comin-power.service"
  '';
}
