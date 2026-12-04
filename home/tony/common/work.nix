{
  config,
  lib,
  osConfig,
  pkgs,
  ...
}:
let
  secret = name: config.lib.file.mkOutOfStoreSymlink osConfig.sops.secrets.${name}.path;
in
{
  # aws vpn
  home.activation.awsvpnclient-metrics = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    run install -Dm644 ${pkgs.writeText "Preferences" ''{"Version":"1","IsMetricsEnabled":false}''} \
      "$HOME/.config/AWSVPNClient/Preferences"
  '';

  # aws: dev, stage, prod and shared through IAM Identity Center (no keys on disk); only the payer profile
  # (edge-payer) still has a static key, in the aws-credentials secret. Log in with `awslogin` (device code:
  # approve the printed URL and code on any device, so it works on a headless host)
  programs.fish.shellAliases.awslogin = "aws sso login --sso-session edge --use-device-code";

  # credentials
  home.file = {
    ".npmrc".source = secret "npmrc";
    ".aws/config".text = ''
      [sso-session edge]
      sso_start_url = https://d-9a67024f3b.awsapps.com/start
      sso_region = us-east-2
      sso_registration_scopes = sso:account:access

      [profile edge-dev]
      sso_session = edge
      sso_account_id = 137758003362
      sso_role_name = AdministratorAccess
      region = us-east-2
      output = json

      [profile edge-stage]
      sso_session = edge
      sso_account_id = 037315861107
      sso_role_name = AdministratorAccess
      region = us-east-2
      output = json

      [profile edge-prod]
      sso_session = edge
      sso_account_id = 642237984057
      sso_role_name = AdministratorAccess
      region = us-east-2
      output = json

      [profile edge-shared]
      sso_session = edge
      sso_account_id = 553243669289
      sso_role_name = AdministratorAccess
      region = us-east-2
      output = json

      [profile edge-payer]
      region = us-east-2
      output = json
    '';
    ".aws/credentials".source = secret "aws-credentials";
    ".snowsql/config".source = secret "snowsql-config";
    ".snowflake/connections.toml".source = secret "snowflake-connections";
    ".edge-cli.toml".source =
      config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.edge-cli/config.toml";
  };

  # apps
  home.packages = [
    pkgs.mongosh
    pkgs.snowsql
  ];
}
