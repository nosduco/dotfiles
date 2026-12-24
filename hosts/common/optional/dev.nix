{
  # docker
  virtualisation.docker = {
    enable = true;
    enableOnBoot = false;
  };
  users.users.tony.extraGroups = [ "docker" ];
}
