{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.desktop.shell.hyprlauncher;
  defaults = config.my.home.desktop.defaults;
  hyprtoolkitPath = "${config.xdg.configHome}/hypr/hyprtoolkit.conf";
in
{
  options.my.home.desktop.shell.hyprlauncher = {
    enable = lib.mkEnableOption "Hyprlauncher application launcher with Matugen hyprtoolkit theming";
  };

  config = lib.mkIf cfg.enable {
    services.hyprlauncher = {
      enable = true;

      settings = {
        cache = {
          enabled = true;
        };
        finders = {
          desktop_icons = true;
          math_prefix = "=";
        };
        general = {
          grab_focus = true;
        };
        ui = {
          window_size = "400 260";
        };
      };
    };

    my.home.theme.matugen.targets.hyprtoolkit = {
      template = pkgs.writeText "matugen-hyprtoolkit.conf" ''
        background = 0xFF{{ colors.background.default.hex_stripped }}
        base = 0xFF{{ colors.surface.default.hex_stripped }}
        alternate_base = 0xFF{{ colors.surface_container.default.hex_stripped }}
        text = 0xFF{{ colors.on_surface.default.hex_stripped }}
        bright_text = 0xFF{{ colors.primary.default.hex_stripped }}
        accent = 0xFF{{ colors.primary.default.hex_stripped }}
        accent_secondary = 0xFF{{ colors.secondary.default.hex_stripped }}

        font_family = ${defaults.font.sans}
        font_family_monospace = ${defaults.font.monospace}
      '';
      outputPath = hyprtoolkitPath;
      fallback = ''
        background = 0xFF11111b
        base = 0xFF1e1e2e
        alternate_base = 0xFF181825
        text = 0xFFcdd6f4
        bright_text = 0xFF89b4fa
        accent = 0xFF89b4fa
        accent_secondary = 0xFF94e2d5

        font_family = ${defaults.font.sans}
        font_family_monospace = ${defaults.font.monospace}
      '';
    };

    systemd.user.paths.hyprlauncher-theme = {
      Unit = {
        Description = "Watch Matugen hyprtoolkit config changes";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Path = {
        PathChanged = hyprtoolkitPath;
        Unit = "hyprlauncher-theme.service";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    systemd.user.services.hyprlauncher-theme = {
      Unit = {
        Description = "Restart hyprlauncher on theme change";
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.systemd}/bin/systemctl --user try-restart hyprlauncher.service";
      };
    };
  };
}
