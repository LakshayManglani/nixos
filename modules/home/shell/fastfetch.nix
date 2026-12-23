{ config, lib, ... }:

let
  cfg = config.my.home.shell.fastfetch;
in
{
  options.my.home.shell.fastfetch = {
    enable = lib.mkEnableOption "fastfetch system information tool";
  };

  config = lib.mkIf cfg.enable {
    programs.fastfetch.enable = true;
  };
}
