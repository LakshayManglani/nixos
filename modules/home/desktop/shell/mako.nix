{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.desktop.shell.mako;
  matugenDir = config.my.home.theme.matugen.cacheDir;
in
{
  options.my.home.desktop.shell.mako = {
    enable = lib.mkEnableOption "Mako Wayland notification daemon with Matugen theming";
  };

  config = lib.mkIf cfg.enable {
    services.mako = {
      enable = true;

      settings = {
        width = 360;
        height = 120;

        margin = "12";
        padding = "12";

        border-size = 2;
        border-radius = 12;

        default-timeout = 5000;
        ignore-timeout = false;

        layer = "overlay";
        anchor = "top-right";

        max-visible = 5;
        markup = true;
        icons = true;
        actions = true;

        # Fallback colors overridden by Matugen include below
        background-color = "#000000";
        border-color = "#FFFFFF";
        include = "${matugenDir}/mako.conf";

        "actionable=true" = {
          anchor = "top-left";
        };
      };
    };

    systemd.user.services.mako = {
      Unit = {
        Description = "Lightweight Wayland notification daemon";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };

      Service = {
        Type = "dbus";
        BusName = "org.freedesktop.Notifications";
        ExecStart = "${pkgs.mako}/bin/mako";
        ExecReload = "${pkgs.mako}/bin/makoctl reload";
        Restart = "on-failure";
      };

      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    my.home.theme.matugen.targets.mako = {
      template = pkgs.writeText "matugen-mako.conf" ''
        background-color={{ colors.surface_container.default.hex }}a6
        text-color={{ colors.on_surface.default.hex }}
        border-color={{ colors.primary.default.hex }}
        progress-color=over {{ colors.primary_container.default.hex }}
      '';
      outputPath = "${matugenDir}/mako.conf";
      fallback = ''
        background-color=#181825a6
        text-color=#cdd6f4
        border-color=#89b4fa
        progress-color=over #45475a
      '';
    };

    systemd.user.paths.mako-theme = {
      Unit = {
        Description = "Watch Matugen Mako config changes";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Path = {
        PathChanged = "${matugenDir}/mako.conf";
        Unit = "mako-theme.service";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    systemd.user.services.mako-theme = {
      Unit = {
        Description = "Reload Mako on theme change";
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.systemd}/bin/systemctl --user try-reload-or-restart mako.service";
      };
    };
  };
}
