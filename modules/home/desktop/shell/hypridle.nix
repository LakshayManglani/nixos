{ config, lib, ... }:

let
  cfg = config.my.home.desktop.shell.hypridle;
  defaults = config.my.home.desktop.defaults;
in
{
  options.my.home.desktop.shell.hypridle = {
    enable = lib.mkEnableOption "Hypridle session idle daemon";
  };

  config = lib.mkIf cfg.enable {
    services.hypridle = {
      enable = true;

      settings = {
        general = {
          lock_cmd = "pidof ${defaults.locker} || ${defaults.locker}";
          before_sleep_cmd = "loginctl lock-session";
          after_sleep_cmd = defaults.dpmsOnCmd;
          inhibit_sleep = 3;
        };

        listener = [
          {
            # 5 minutes
            timeout = 300;
            on-timeout = "loginctl lock-session";
          }

          {
            # 5 minutes 30 seconds
            timeout = 330;
            on-timeout = defaults.dpmsOffCmd;
            on-resume = defaults.dpmsOnCmd;
          }
        ];
      };
    };
  };
}
