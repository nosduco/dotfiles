{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  # state
  system.stateVersion = "26.05";
  system.configurationRevision = inputs.self.rev or inputs.self.dirtyRev or null;

  # core imports
  imports = [
    inputs.disko.nixosModules.disko
    ./home-manager.nix
    ./fonts.nix
    ./network.nix
    ./sops.nix
    ./work.nix
  ];

  # platform
  nixpkgs.hostPlatform = "x86_64-linux";
  nixpkgs.config.allowUnfree = true;

  # claude-code pin
  nixpkgs.overlays = [
    (_: prev: {
      claude-code =
        let
          version = "2.1.354";
        in
        if lib.versionAtLeast prev.claude-code.version version then
          lib.warn "nixpkgs has claude-code ${prev.claude-code.version}: drop the overlay" prev.claude-code
        else
          prev.claude-code.override {
            manifest = {
              inherit version;
              platforms.linux-x64 = {
                binary = "claude.zst";
                checksum = "0c55b4b22dc71e21a9083c3850a413c9659d820ef7fd56dd3faaacd463317b3b";
              };
            };
          };
    })
  ];

  # nix
  nix.optimise = {
    automatic = true;
    dates = [ "weekly" ];
  };
  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    substituters = [ "https://nix.tuxcloud.xyz/dotfiles" ];
    trusted-public-keys = [ "dotfiles:k0K3s3Ow0wzObZyw4YiBK6+SFacti0CSfowKkN4E0Z8=" ];
    connect-timeout = 5;
    fallback = true;
  };

  # boot
  boot = {
    loader.systemd-boot.enable = true;
    loader.efi.canTouchEfiVariables = true;
    kernelPackages = pkgs.linuxPackages_latest;
  };

  # hardware
  zramSwap.enable = true;
  boot.kernel.sysctl = {
    "vm.swappiness" = 100;
    "vm.page-cluster" = 0;
  };

  # btrfs
  services.btrfs.autoScrub.enable = true;
  virtualisation.vmVariant.services.btrfs.autoScrub.enable = lib.mkForce false;

  # users
  users.users.tony = {
    isNormalUser = true;
    extraGroups = [ "wheel" ];
    initialPassword = "test";
    shell = pkgs.fish;
  };

  # locale
  time.timeZone = "America/New_York";

  # programs
  programs.fish.enable = true;
  programs.fish.useBabelfish = true;
  programs.nix-ld.enable = true;
  programs.nh = {
    enable = true;
    package = pkgs.symlinkJoin {
      inherit (pkgs.nh) pname version meta;
      paths = [ pkgs.nh ];
      nativeBuildInputs = [ pkgs.makeWrapper ];
      postBuild = "wrapProgram $out/bin/nh --unset TMUX";
    };
    flake = "/home/tony/.dotfiles";
    clean = {
      enable = true;
      extraArgs = "--keep 5 --keep-since 7d";
    };
  };
  warnings =
    lib.optional (lib.versions.majorMinor pkgs.nh.version != "4.5")
      "nh ${pkgs.nh.version}: check nh#881 for a rom option to draw live under tmux, then drop the TMUX wrapper or bump this check";

  # environment
  environment.localBinInPath = true;

  # ssh
  programs.ssh.knownHosts."tux-pve.nosnet".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIKg4b4qSd+oh1pUDCaAqsXGDs8/Fd1ByWUfRKR78jhh7";
  programs.ssh.knownHosts."daemon.tux.nosnet".publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINXnQa509tVkn53Td0F3IeFfgoJJVHWC0vUpzk9YgbLK";
  programs.ssh.knownHosts.nighthawk.publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIMPlW673eENCU0CxjJJAHpw4vJ8dse22M71b1nv+dCfI";
  programs.ssh.knownHosts.voyager.publicKey =
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIC4gbH1su/azuHj0qjz2T7ErdxdPeB7rNdBrqqvCD31b";
}
