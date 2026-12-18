{ config, pkgs, ... }:

{
  programs.waybar = {
    enable = true;

    systemd.enable = true;

    settings = [
      {
        layer = "top";
        position = "top";
        margin-top = 8;
        margin-left = 8;
        margin-right = 8;
        margin-bottom = 0;

        modules-left = [
          "hyprland/workspaces"
          "hyprland/submap"
        ];

        "hyprland/submap" = {
          format = "-- {} --";
          tooltip = false;
        };

        modules-center = [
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
    ];

    style = ''
      @import "${config.xdg.cacheHome}/matugen/waybar.css";

      * {
        font-family: "BigBlueTermPlus Nerd Font Mono", monospace;
        font-size: 12px;
        min-height: 0;
      }

      window#waybar {
        background-color: alpha(@surface, 0.5);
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

  systemd.user.paths.waybar-theme = {
    Unit = {
      Description = "Watch Matugen Waybar CSS changes";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Path = {
      PathChanged = "${config.xdg.cacheHome}/matugen/waybar.css";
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
}
