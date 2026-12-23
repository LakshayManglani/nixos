{ config, lib, ... }:

let
  cfg = config.my.nixos.core.boot;
in
{
  options.my.nixos.core.boot = {
    enable = lib.mkEnableOption "systemd-boot EFI bootloader";
  };

  config = lib.mkIf cfg.enable {
    boot.loader = {
      systemd-boot.enable = true;
      efi.canTouchEfiVariables = true;
      timeout = 1;
    };
  };
}
