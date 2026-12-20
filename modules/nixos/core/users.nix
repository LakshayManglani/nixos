{
  config,
  lib,
  username,
  ...
}:

let
  cfg = config.my.nixos.core.users;
in
{
  options.my.nixos.core.users = {
    enable = lib.mkEnableOption "primary user account configuration";

    name = lib.mkOption {
      type = lib.types.str;
      default = username;
      description = "Primary normal user name.";
    };

    extraGroups = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [
        "wheel"
        "networkmanager"
      ];
      description = "Supplementary groups for the primary user.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.users.${cfg.name} = {
      isNormalUser = true;
      extraGroups = cfg.extraGroups;
    };
  };
}
