{
  config,
  lib,
  username,
  ...
}:

let
  cfg = config.my.home.core.identity;
in
{
  options.my.home.core.identity = {
    enable = lib.mkEnableOption "Home Manager user identity and stateVersion";

    username = lib.mkOption {
      type = lib.types.str;
      default = username;
      description = "Home Manager username.";
    };

    homeDirectory = lib.mkOption {
      type = lib.types.str;
      default = "/home/${cfg.username}";
      description = "User home directory.";
    };

    stateVersion = lib.mkOption {
      type = lib.types.str;
      default = "26.11";
      description = "Home Manager stateVersion.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.username = cfg.username;
    home.homeDirectory = cfg.homeDirectory;
    home.stateVersion = cfg.stateVersion;
  };
}
