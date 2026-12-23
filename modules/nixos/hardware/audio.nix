{ config, lib, ... }:

let
  cfg = config.my.nixos.hardware.audio;
in
{
  options.my.nixos.hardware.audio = {
    enable = lib.mkEnableOption "PipeWire audio stack";

    shareSink.enable = lib.mkEnableOption "echo-free ShareAudio virtual sink for screen sharing";
  };

  config = lib.mkIf cfg.enable {
    services.pipewire = {
      enable = true;
      alsa.enable = true;
      alsa.support32Bit = true;
      pulse.enable = true;

      extraConfig.pipewire-pulse = lib.mkIf cfg.shareSink.enable {
        "99-share-sink" = {
          "pulse.cmd" = [
            {
              cmd = "load-module";
              args = "module-null-sink sink_name=share_audio sink_properties=device.description=ShareAudio";
            }
            {
              cmd = "load-module";
              args = "module-loopback source=share_audio.monitor latency_msec=20";
            }
          ];
        };
      };
    };
  };
}
