{ config, lib, ... }:

let
  cfg = config.my.home.shell.yazi;
in
{
  options.my.home.shell.yazi = {
    enable = lib.mkEnableOption "Yazi terminal file manager";
  };

  config = lib.mkIf cfg.enable {
    programs.yazi.enable = true;
  };
}
