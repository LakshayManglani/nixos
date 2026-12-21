{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.communication.telegram;
in
{
  options.my.home.apps.communication.telegram = {
    enable = lib.mkEnableOption "Telegram Desktop messaging client";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      telegram-desktop
    ];
  };
}
