{ config, lib, ... }:

let
  cfg = config.my.home.shell.git;
in
{
  options.my.home.shell.git = {
    enable = lib.mkEnableOption "Git user configuration";

    userName = lib.mkOption {
      type = lib.types.str;
      default = "Lakshay Manglani";
      description = "Git user.name.";
    };

    userEmail = lib.mkOption {
      type = lib.types.str;
      default = "lakshaymanglani2212@gmail.com";
      description = "Git user.email.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.git = {
      enable = true;

      settings = {
        user = {
          name = cfg.userName;
          email = cfg.userEmail;
        };

        init = {
          defaultBranch = "main";
        };

        push = {
          autoSetupRemote = true;
        };
      };
    };
  };
}
