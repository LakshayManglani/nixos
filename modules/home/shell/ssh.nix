{ config, lib, ... }:

let
  cfg = config.my.home.shell.ssh;
in
{
  options.my.home.shell.ssh = {
    enable = lib.mkEnableOption "SSH client configuration";
  };

  config = lib.mkIf cfg.enable {
    programs.ssh = {
      enable = true;
      enableDefaultConfig = false;

      settings = {
        "*" = {
          AddKeysToAgent = "yes";
        };

        "github.com" = {
          User = "git";
          IdentityFile = "~/.ssh/id_ecdsa";
          IdentitiesOnly = true;
        };
      };
    };
  };
}
