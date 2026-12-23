{
  config,
  osConfig,
  pkgs,
  lib,
  ...
}:
let
  machines =
    map
      (name: {
        id = builtins.hashString "md5" name;
        label = name;
        target = name;
        session = "default";
        enabled = true;
      })
      (
        lib.remove osConfig.networking.hostName [
          "daemon"
          "nighthawk"
          "voyager"
        ]
      );
in
{
  # android
  home.packages = [ pkgs.android-studio ];

  # clipboard
  services.wl-clip-persist = {
    enable = true;
    clipboardType = "regular";
  };

  # ssh
  programs.ssh.settings."nighthawk voyager".ProxyCommand =
    "${lib.getExe osConfig.services.tailscale.package} nc %h %p";

  # herdr server
  systemd.user.services.herdr = {
    Unit.After = [ "graphical-session.target" ];
    Install.WantedBy = [ "graphical-session.target" ];
  };

  # herdr machines
  home.activation.herdrMachines = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    endpoints=${config.xdg.stateHome}/herdr/client/endpoints.json
    run mkdir -p "$(dirname "$endpoints")"
    [ -s "$endpoints" ] || run echo '{"version":1,"ssh":[]}' > "$endpoints"
    if ${lib.getExe pkgs.jq} --argjson want ${lib.escapeShellArg (builtins.toJSON machines)} '
      if .version != 1 then error("unknown version") else . end
      | [.ssh[].label] as $have
      | .ssh += [$want[] | select(.label | IN($have[]) | not)]
    ' "$endpoints" > "$endpoints.new"; then
      run mv "$endpoints.new" "$endpoints"
    else
      warnEcho "herdr machines not registered"
    fi
  '';
}
