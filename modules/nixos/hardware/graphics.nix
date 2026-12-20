{ config, lib, ... }:

let
  cfg = config.my.nixos.hardware.graphics;
in
{
  options.my.nixos.hardware.graphics = {
    enable = lib.mkEnableOption "hardware graphics acceleration";
  };

  config = lib.mkIf cfg.enable {
    hardware.graphics.enable = true;
  };
}
