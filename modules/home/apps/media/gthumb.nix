{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.media.gthumb;
in
{
  options.my.home.apps.media.gthumb = {
    enable = lib.mkEnableOption "gThumb image viewer and folder gallery";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      gthumb
    ];
  };
}
