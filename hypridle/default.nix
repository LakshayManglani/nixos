{ ... }:

{
  services.hypridle = {
    enable = true;

    settings = {
      general = {
        lock_cmd = "pidof hyprlock || hyprlock";
        before_sleep_cmd = "loginctl lock-session";
        after_sleep_cmd = "hyprctl dispatch dpms on";

        inhibit_sleep = 3;
      };

      listener = [
        {
          # 5 minutes
          timeout = 300;

          # Lock the session
          on-timeout = "loginctl lock-session";
        }

        {
          # 5 minutes 30 seconds
          timeout = 330;

          # Turn displays off
          on-timeout = "hyprctl dispatch dpms off";

          # Turn displays back on when activity resumes
          on-resume = "hyprctl dispatch dpms on";
        }
      ];
    };
  };
}
