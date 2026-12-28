{
  imports = [
    ../common
    ../desktop
    ./ableton.nix
    ./apps.nix
    ./streamcontroller.nix
    ./hyprland.nix
    ./waybar.nix
    ./updates.nix
  ];

  # backup
  backup.sources = [
    ".codex"
    ".local/share/fish/fish_history"
    ".local/share/keyrings"
    ".mixxx"
    ".pi"
  ];
}
