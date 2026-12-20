{ config, lib, ... }:

let
  cfg = config.my.nixos.desktop.compositors.hyprland;
in
{
  options.my.nixos.desktop.compositors.hyprland = {
    enable = lib.mkEnableOption "Hyprland Wayland compositor with UWSM and XWayland";
  };

  config = lib.mkIf cfg.enable {
    programs.hyprland = {
      enable = true;
      withUWSM = true;
      xwayland.enable = true;
    };
  };
}
