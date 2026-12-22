{
  colors,
  config,
  osConfig,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  livesync = pkgs.linkFarm "obsidian-livesync-1.0.34" (
    lib.mapAttrsToList
      (name: hash: {
        inherit name;
        path = pkgs.fetchurl {
          url = "https://github.com/vrtmrz/obsidian-livesync/releases/download/1.0.34/${name}";
          inherit hash;
        };
      })
      {
        "main.js" = "sha256-RdZWf3rE44NuklGdtFT0Fb618cKqGMTEaVG+cRPXf18=";
        "manifest.json" = "sha256-fAKyVtlYHaLw7axku6gQRlKBS0/N6BapyRpfTigWgns=";
        "styles.css" = "sha256-S6AL70F+6Y2aYt2f67eS3GVVlJz8no4GlFCtaZqyufA=";
      }
  );
  notes = "${config.home.homeDirectory}/notes";
  system = pkgs.stdenv.hostPlatform.system;
  spicePkgs = inputs.spicetify-nix.legacyPackages.${system};
  claude-desktop-base = inputs.claude-desktop.packages.${system}.default.override {
    claude-code = pkgs.claude-code;
    qemu = null;
    OVMF = null;
    virtiofsd = null;
  };
  claude-desktop = pkgs.symlinkJoin {
    name = "claude-desktop";
    paths = [ claude-desktop-base ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/claude-desktop \
        --set CHROME_DEVEL_SANDBOX ${claude-desktop-base}/lib/claude-desktop/chrome-sandbox
    '';
  };
  accent = colors.hsl.accent;
  prefix = "${config.home.homeDirectory}/games/battlenet";
  battlenet = "${prefix}/pfx/drive_c/Program Files (x86)";
in
{
  imports = [
    inputs.spicetify-nix.homeManagerModules.spicetify
    inputs.steam-config-nix.homeModules.default
  ];

  # obsidian
  programs.obsidian = {
    enable = true;
    vaults.notes = { };
  };
  home.activation.obsidianLivesync = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    plugin=${notes}/.obsidian/plugins/obsidian-livesync
    if [ ! -e "$plugin/data.json" ]; then
      run mkdir -p "$plugin"
      run install -m644 ${livesync}/* "$plugin"/
      run install -m600 ${osConfig.sops.templates."obsidian-livesync.json".path} "$plugin/data.json"
      if [ ! -e ${notes}/.obsidian/community-plugins.json ]; then
        run install -m644 ${
          pkgs.writeText "community-plugins.json" (builtins.toJSON [ "obsidian-livesync" ])
        } ${notes}/.obsidian/community-plugins.json
      fi
      run touch ${notes}/flag_fetch.md
    fi
  '';

  # vesktop
  programs.vesktop = {
    enable = true;
    settings = {
      minimizeToTray = true;
      arRPC = true;
      enableSplashScreen = false;
      splashBackground = colors.crust;
      spellCheckLanguages = [
        "en-US"
        "en"
      ];
    };
    vencord.settings.plugins.FakeNitro.enabled = true;
  };
  home.file."${config.xdg.configHome}/vesktop/settings.json".force = true;

  # element
  programs.element-desktop = {
    enable = true;
    package = pkgs.element-desktop.override { commandLineArgs = "--password-store=gnome-libsecret"; };
    settings.show_labs_settings = true;
  };

  # prismlauncher
  programs.prismlauncher = {
    enable = true;
    settings = {
      ApplicationTheme = "system";
      Language = "en_US";
      IconTheme = "flat";
      BackgroundCat = "rory-flat";
      AutomaticJavaSwitch = true;
      AutomaticJavaDownload = false;
      UserAskedAboutAutomaticJavaDownload = true;
    };
  };

  # mangohud
  programs.mangohud.enable = true;
  xdg.configFile."MangoHud/MangoHud.conf".source = lib.mkForce (
    pkgs.concatText "MangoHud.conf" [
      "${config.catppuccin.sources.mangohud}/${config.catppuccin.mangohud.flavor}/MangoHud.conf"
      (pkgs.writeText "mangohud-settings" ''

        no_display
        toggle_hud=Control_L+Shift_L+F12
        output_folder=${config.xdg.dataHome}/mangohud
        log_duration=60
      '')
    ]
  );
  xdg.dataFile."mangohud/.keep".text = "";

  # millennium
  xdg.dataFile."Steam/millennium/themes/Adwaita".source = pkgs.fetchFromGitHub {
    owner = "nosduco";
    repo = "Adwaita-for-Steam";
    rev = "c13bbf4e3df2eb7ebe01b0a3e38597efbf1f6e57";
    hash = "sha256-+t0t5OWudV8HIr06e/dFwBaaAqL7WbE7laM7ENMS5bw=";
  };
  xdg.configFile."millennium/config.json" = {
    force = true;
    text = builtins.toJSON {
      general = {
        checkForMillenniumUpdates = false;
        checkForPluginAndThemeUpdates = false;
        accentColor = colors.accent;
      };
      misc.hasShownWelcomeModal = true;
      themes = {
        activeTheme = "Adwaita";
        conditions.Adwaita = {
          "Color theme" = "Catppuccin ${lib.toSentenceCase config.catppuccin.flavor}";
          "Accent color" = "System";
        };
      };
    };
  };

  # battle.net
  programs.steam.config = {
    enable = true;
    nonSteamApps."Battle.net" = {
      target = "${battlenet}/Battle.net/Battle.net Launcher.exe";
      prefixPath = prefix;
      compatTool = "GE-Proton";
      env = {
        PROTON_ENABLE_WAYLAND = 1;
        WAYLANDDRV_PRIMARY_MONITOR = config.host.monitors.main;
      };
      args = [
        "--in-process-gpu"
        "--disable-gpu"
      ];
      artwork.icon = ./battlenet.png;
    };
  };
  home.file."games/wow".source = config.lib.file.mkOutOfStoreSymlink "${battlenet}/World of Warcraft";

  # media
  programs.mpv = {
    enable = true;
    config.hwdec = "auto";
  };

  # spotify
  programs.spicetify = {
    enable = true;
    theme = spicePkgs.themes.text;
    customColorScheme = lib.mapAttrs (_: lib.removePrefix "#") {
      accent = colors.accent;
      accent-active = colors.accent;
      accent-inactive = colors.base;
      banner = colors.accent;
      border-active = colors.accent;
      border-inactive = colors.surface0;
      header = colors.surface2;
      highlight = colors.surface2;
      main = colors.base;
      notification = colors.blue;
      notification-error = colors.red;
      subtext = colors.subtext0;
      text = colors.text;
    };
    enabledSnippets = [
      ''
        :root {
          --display-coverart-image: block;
          --display-header-image: block;
          --display-tracklist-image: block;
        }
      ''
    ];
    experimentalFeatures = true;
  };

  # office
  programs.libreoffice.enable = true;

  # chromium
  programs.chromium.enable = true;
  xdg.desktopEntries.google-meet = {
    name = "Google Meet";
    exec = "chromium --app=https://meet.google.com";
    icon = "google-meet";
  };

  # claude desktop
  xdg.configFile = {
    "Claude/themes.d/catppuccin-mocha-peach.json".text = builtins.toJSON {
      extends = "catppuccin-mocha";
      dark = {
        "--accent-brand" = accent;
        "--accent-000" = accent;
        "--accent-100" = accent;
        "--accent-200" = accent;
        "--accent-900" = colors.hsl.surface1;
        "--brand-000" = accent;
        "--brand-100" = accent;
        "--brand-200" = accent;
        "--claude-accent-clay" = colors.accent;
      };
    };
    "Claude/claude-desktop-extra.jsonc" = {
      force = true;
      text = builtins.toJSON { activeTheme = "catppuccin-mocha-peach"; };
    };
  };

  # planify
  dconf.settings."io/github/alainm23/planify".run-in-background = true;

  # apps
  home.packages = [
    claude-desktop
    inputs.helium.packages.${system}.helium-widevine
  ]
  ++ (with pkgs; [
    bluetui
    gnome-calendar
    gnome-disk-utility
    ledger-live-desktop
    losslesscut-bin
    loupe
    mixxx
    multiviewer-for-f1
    nvtop
    photocraft
    planify
    prusa-slicer
    redact
    simple-scan
  ]);
}
