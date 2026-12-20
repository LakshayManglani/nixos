{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.terminals.ghostty;
  matugenDir = config.my.home.theme.matugen.cacheDir;
in
{
  options.my.home.apps.terminals.ghostty = {
    enable = lib.mkEnableOption "Ghostty terminal emulator with Matugen theming";
  };

  config = lib.mkIf cfg.enable {
    programs.ghostty = {
      enable = true;
      settings = {
        window-theme = "ghostty";
        gtk-toolbar-style = "flat";
        background-opacity = 0.65;
        background-blur = true;
        config-file = "?${matugenDir}/ghostty";
      };
    };

    my.home.theme.matugen.targets.ghostty = {
      template = pkgs.writeText "matugen-ghostty" ''
        background = {{ colors.surface.default.hex }}
        foreground = {{ colors.on_surface.default.hex }}
        cursor-color = {{ colors.primary.default.hex }}
        selection-foreground = {{ colors.on_surface.default.hex }}
        selection-background = {{ colors.surface_container_highest.default.hex }}

        palette = 0={{ colors.surface.default.hex }}
        palette = 1={{ colors.error.default.hex }}
        palette = 2={{ colors.tertiary.default.hex }}
        palette = 3={{ colors.secondary.default.hex }}
        palette = 4={{ colors.primary.default.hex }}
        palette = 5={{ colors.primary.default.hex }}
        palette = 6={{ colors.tertiary.default.hex }}
        palette = 7={{ colors.on_surface.default.hex }}
        palette = 8={{ colors.surface_container_highest.default.hex }}
        palette = 9={{ colors.error.default.hex }}
        palette = 10={{ colors.tertiary.default.hex }}
        palette = 11={{ colors.secondary.default.hex }}
        palette = 12={{ colors.primary.default.hex }}
        palette = 13={{ colors.primary.default.hex }}
        palette = 14={{ colors.tertiary.default.hex }}
        palette = 15={{ colors.on_surface.default.hex }}
      '';
      outputPath = "${matugenDir}/ghostty";
      fallback = ''
        background = #1e1e2e
        foreground = #cdd6f4
        cursor-color = #89b4fa
        selection-foreground = #cdd6f4
        selection-background = #313244
      '';
    };

    systemd.user.paths.ghostty-theme = {
      Unit = {
        Description = "Watch Matugen Ghostty theme changes";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Path = {
        PathChanged = "${matugenDir}/ghostty";
        Unit = "ghostty-theme.service";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    systemd.user.services.ghostty-theme = {
      Unit = {
        Description = "Reload Ghostty on theme change";
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.writeShellScript "reload-ghostty-theme" ''
          ${pkgs.procps}/bin/pkill -SIGUSR2 -x .ghostty-wrappe || ${pkgs.procps}/bin/pkill -SIGUSR2 -x ghostty || true
        ''}";
      };
    };
  };
}
