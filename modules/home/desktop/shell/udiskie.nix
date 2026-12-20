{ config, lib, ... }:

let
  cfg = config.my.home.desktop.shell.udiskie;
in
{
  options.my.home.desktop.shell.udiskie = {
    enable = lib.mkEnableOption "udiskie removable media tray daemon";
  };

  config = lib.mkIf cfg.enable {
    services.udiskie = {
      enable = true;
      automount = true;
      notify = true;
      tray = "auto";
    };
  };
}
