{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.media.blender;
in
{
  options.my.home.apps.media.blender = {
    enable = lib.mkEnableOption "Blender 3D creation suite and video sequence editor";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      blender
    ];
  };
}
