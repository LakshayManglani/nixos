{ config, lib, ... }:

let
  cfg = config.my.nixos.desktop.screenRecorder;
in
{
  options.my.nixos.desktop.screenRecorder = {
    enable = lib.mkEnableOption "gpu-screen-recorder system wrapper";
  };

  config = lib.mkIf cfg.enable {
    programs.gpu-screen-recorder.enable = true;
  };
}
