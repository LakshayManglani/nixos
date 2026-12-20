{ config, lib, ... }:

let
  cfg = config.my.home.apps.media.obsStudio;
in
{
  options.my.home.apps.media.obsStudio = {
    enable = lib.mkEnableOption "OBS Studio";
  };

  config = lib.mkIf cfg.enable {
    programs.obs-studio.enable = true;
  };
}
