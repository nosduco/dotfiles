{ osConfig, lib, ... }:
{
  # ssh
  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    includes = [ osConfig.sops.secrets.ssh-hosts.path ];
    settings = {
      "*" = {
        AddKeysToAgent = "yes";
        # daemon has no agent and its hybrid key has a passphrase: an unattended push would block on the prompt.
        IdentityFile =
          lib.optional (osConfig.networking.hostName != "daemon") "~/.ssh/id_mldsa44_ed25519"
          ++ [ "~/.ssh/id_ecdsa_p384" ];
      };
      "pve pve.tux" = {
        HostName = "pve.tux.nosnet";
        User = "root";
        ForwardAgent = "yes";
      };
      "gameserver gameserver.tux" = {
        HostName = "gameserver.tux.nosnet";
        User = "tony";
      };
      "home home.tux" = {
        HostName = "home.tux.nosnet";
        User = "root";
      };
      "daemon daemon.tux".HostName = "daemon.tux.nosnet";
    };
  };
}
