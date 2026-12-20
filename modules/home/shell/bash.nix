{ config, lib, ... }:

let
  cfg = config.my.home.shell.bash;
in
{
  options.my.home.shell.bash = {
    enable = lib.mkEnableOption "Bash interactive shell configuration";
  };

  config = lib.mkIf cfg.enable {
    programs.bash = {
      enable = true;
      shellAliases = {
        btw = "echo I use NixOS, btw";
      };
    };
  };
}
