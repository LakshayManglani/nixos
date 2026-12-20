{ config, lib, ... }:

let
  cfg = config.my.home.desktop.shell.hyprpolkitagent;
in
{
  options.my.home.desktop.shell.hyprpolkitagent = {
    enable = lib.mkEnableOption "Hyprland Polkit authentication agent";
  };

  config = lib.mkIf cfg.enable {
    services.hyprpolkitagent.enable = true;
  };
}
