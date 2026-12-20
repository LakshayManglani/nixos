{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.desktop.shell.hyprlock;
  matugenDir = config.my.home.theme.matugen.cacheDir;
in
{
  options.my.home.desktop.shell.hyprlock = {
    enable = lib.mkEnableOption "Hyprlock screen locker with Matugen theming";
  };

  config = lib.mkIf cfg.enable {
    programs.hyprlock = {
      enable = true;

      settings = {
        source = [
          "${matugenDir}/hyprlock.conf"
        ];

        general = {
          hide_cursor = true;
          ignore_empty_input = true;
        };

        background = [
          {
            path = "screenshot";
            blur_passes = 3;
            blur_size = 4;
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

    my.home.theme.matugen.targets.hyprlock = {
      template = pkgs.writeText "matugen-hyprlock.conf" ''
        $primary = rgb({{ colors.primary.default.hex_stripped }})
        $secondary = rgb({{ colors.secondary.default.hex_stripped }})
        $surface = rgb({{ colors.surface.default.hex_stripped }})
        $on_surface = rgb({{ colors.on_surface.default.hex_stripped }})
        $outline = rgb({{ colors.outline.default.hex_stripped }})
        $error = rgb({{ colors.error.default.hex_stripped }})
      '';
      outputPath = "${matugenDir}/hyprlock.conf";
      fallback = ''
        $primary = rgb(89b4fa)
        $secondary = rgb(94e2d5)
        $surface = rgb(1e1e2e)
        $on_surface = rgb(cdd6f4)
        $outline = rgb(585b70)
        $error = rgb(f38ba8)
      '';
    };
  };
}
