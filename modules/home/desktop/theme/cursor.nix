{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.theme.cursor;
in
{
  options.my.home.theme.cursor = {
    enable = lib.mkEnableOption "Hyprcursor / Xcursor theme";
  };

  config = lib.mkIf cfg.enable {
    home.pointerCursor = {
      enable = true;
      hyprcursor = {
        enable = true;
        size = 24;
      };
      package = pkgs.rose-pine-hyprcursor;
      name = "rose-pine-hyprcursor";
      size = 24;
    };
  };
}
