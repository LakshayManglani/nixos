{ config, ... }:

{
  programs.hyprlock = {
    enable = true;

    settings = {
      source = [
        "${config.xdg.cacheHome}/matugen/hyprlock.conf"
      ];

      general = {
        hide_cursor = true;
        ignore_empty_input = true;
      };

      background = [
        {
          path = "screenshot";
          blur_passes = 3;
          blur_size = 8;
        }
      ];

      input-field = [
        {
          size = "300, 60";
          position = "0, -80";
          monitor = "";

          dots_center = true;
          fade_on_empty = false;

          outline_thickness = 2;
          rounding = 12;

          outer_color = "$primary";
          inner_color = "$surface";
          font_color = "$on_surface";
          check_color = "$secondary";
          fail_color = "$error";

          placeholder_text = "Password...";

          shadow_passes = 2;
        }
      ];

      label = [
        {
          text = "$TIME";
          color = "$on_surface";
          font_size = 64;
          position = "0, 120";
          halign = "center";
          valign = "center";
        }

        {
          text = "Locked";
          color = "$primary";
          font_size = 18;
          position = "0, 40";
          halign = "center";
          valign = "center";
        }
      ];
    };
  };
}
