{ config, lib, ... }:

let
  cfg = config.my.home.apps.browsers.firefox;
in
{
  options.my.home.apps.browsers.firefox = {
    enable = lib.mkEnableOption "Firefox web browser";
  };

  config = lib.mkIf cfg.enable {
    programs.firefox.enable = true;
  };
}
