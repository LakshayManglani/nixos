{ config, lib, ... }:

let
  cfg = config.my.nixos.hardware.bluetooth;
in
{
  options.my.nixos.hardware.bluetooth = {
    enable = lib.mkEnableOption "Bluetooth hardware and Blueman applet";
  };

  config = lib.mkIf cfg.enable {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    services.blueman.enable = true;
  };
}
