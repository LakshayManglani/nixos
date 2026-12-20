{ config, lib, ... }:

let
  cfg = config.my.home.apps.browsers.brave;
in
{
  options.my.home.apps.browsers.brave = {
    enable = lib.mkEnableOption "Brave web browser";
  };

  config = lib.mkIf cfg.enable {
    programs.brave.enable = true;
  };
}
