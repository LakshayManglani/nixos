{ config, lib, ... }:

let
  cfg = config.my.nixos.hardware.audio;
in
{
  options.my.nixos.hardware.audio = {
    enable = lib.mkEnableOption "PipeWire audio stack";
  };

  config = lib.mkIf cfg.enable {
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;
    };
  };
}
