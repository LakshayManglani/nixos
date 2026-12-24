{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.desktop.shell.waybar;
  defaults = config.my.home.desktop.defaults;
  matugenDir = config.my.home.theme.matugen.cacheDir;
  isHyprland = defaults.compositor == "hyprland";
in
{
  options.my.home.desktop.shell.waybar = {
    enable = lib.mkEnableOption "Waybar status bar with compositor-aware modules and Matugen CSS";
  };

  config = lib.mkIf cfg.enable {
    my.home.desktop.defaults.toggleBarCmd =
      lib.mkDefault "${pkgs.systemd}/bin/systemctl --user kill -s SIGUSR1 waybar.service";

    programs.waybar = {
      enable = true;
      systemd.enable = true;

      settings = [
        (
          {
            layer = "top";
            position = "top";
            margin-top = 8;
            margin-left = 8;
            margin-right = 8;
            margin-bottom = 0;

            modules-left = lib.optionals isHyprland [
              "hyprland/workspaces"
              "hyprland/submap"
            ];

            modules-center = lib.optionals isHyprland [
              "hyprland/window"
            ];

            modules-right = [
              "network"
              "bluetooth"
              "wireplumber"
              "cpu"
              "memory"
              "battery"
              "tray"
              "clock"
            ];
          }
          // lib.optionalAttrs isHyprland {
            "hyprland/submap" = {
              format = "-- {} --";
              tooltip = false;
            };
          }
        )
      ];

      style = ''
        @import "${matugenDir}/waybar.css";

        * {
          font-family: "${defaults.font.monospace}", monospace;
          font-size: ${toString defaults.font.size}px;
          min-height: 0;
        }

        window#waybar {
          background-color: alpha(@surface, 0.62);
          color: @on_surface;
          border: 2px solid @outline;
          border-radius: 12px;
        }

        .modules-left {
          padding-left: 8px;
        }

        .modules-right {
          padding-right: 8px;
        }

        #workspaces button {
          color: @on_surface;
          padding: 4px 4px;
          margin: 8px 4px 9px 4px;
          border-radius: 16px;
          background-color: transparent;
        }

        #workspaces button.active {
          background-color: @primary;
          color: @on_primary;
        }

        #workspaces button.urgent {
          background-color: @error;
          color: @on_primary;
        }

        #window,
        #submap,
        #network,
        #bluetooth,
        #wireplumber,
        #cpu,
        #memory,
        #battery,
        #tray,
        #clock {
          padding: 4px 4px;
          margin: 8px 4px 9px 4px;
          border-radius: 8px;
          background-color: @surface_container;
          color: @on_surface;
        }

        #submap {
          padding: 4px 10px;
          background-color: @primary;
          color: @on_primary;
          font-weight: bold;
        }

        #clock {
          background-color: @primary_container;
        }
      '';
    };

    my.home.theme.matugen.targets.waybar = {
      template = pkgs.writeText "matugen-waybar.css" ''
        @define-color background {{ colors.background.default.hex }};
        @define-color surface {{ colors.surface.default.hex }};
        @define-color surface_container {{ colors.surface_container.default.hex }};
        @define-color surface_container_high {{ colors.surface_container_high.default.hex }};
        @define-color primary {{ colors.primary.default.hex }};
        @define-color on_primary {{ colors.on_primary.default.hex }};
        @define-color primary_container {{ colors.primary_container.default.hex }};
        @define-color secondary {{ colors.secondary.default.hex }};
        @define-color on_surface {{ colors.on_surface.default.hex }};
        @define-color outline {{ colors.outline.default.hex }};
        @define-color error {{ colors.error.default.hex }};
      '';
      outputPath = "${matugenDir}/waybar.css";
      fallback = ''
        @define-color background #11111b;
        @define-color surface #1e1e2e;
        @define-color surface_container #181825;
        @define-color surface_container_high #313244;
        @define-color primary #89b4fa;
        @define-color on_primary #11111b;
        @define-color primary_container #45475a;
        @define-color secondary #94e2d5;
        @define-color on_surface #cdd6f4;
        @define-color outline #585b70;
        @define-color error #f38ba8;
      '';
    };

    systemd.user.paths.waybar-theme = {
      Unit = {
        Description = "Watch Matugen Waybar CSS changes";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Path = {
        PathChanged = "${matugenDir}/waybar.css";
        Unit = "waybar-theme.service";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    systemd.user.services.waybar-theme = {
      Unit = {
        Description = "Reload Waybar on theme change";
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.systemd}/bin/systemctl --user try-reload-or-restart waybar.service";
      };
    };
  };
}
