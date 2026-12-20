{ config, lib, ... }:

let
  cfg = config.my.nixos.core.locale;
in
{
  options.my.nixos.core.locale = {
    enable = lib.mkEnableOption "timezone, locale, and console keymap";

    timeZone = lib.mkOption {
      type = lib.types.str;
      default = "Asia/Kolkata";
      description = "System timezone.";
    };

    defaultLocale = lib.mkOption {
      type = lib.types.str;
      default = "en_US.UTF-8";
      description = "Default system locale.";
    };

    keyMap = lib.mkOption {
      type = lib.types.str;
      default = "us";
      description = "TTY console keymap.";
    };
  };

  config = lib.mkIf cfg.enable {
    time.timeZone = cfg.timeZone;
    i18n.defaultLocale = cfg.defaultLocale;
    console.keyMap = cfg.keyMap;
  };
}
