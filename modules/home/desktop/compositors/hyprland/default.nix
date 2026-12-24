{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.desktop.compositors.hyprland;
  defaults = config.my.home.desktop.defaults;
  matugenDir = config.my.home.theme.matugen.cacheDir;

  applyHyprColors = pkgs.writeShellScript "apply-hyprland-colors" ''
    FILE="${matugenDir}/hyprland.lua"
    [ -f "$FILE" ] || exit 0
    c1=$(${pkgs.gnused}/bin/sed -n 's/^[[:space:]]*active_border_1 = "\([^"]*\)".*/\1/p' "$FILE")
    c2=$(${pkgs.gnused}/bin/sed -n 's/^[[:space:]]*active_border_2 = "\([^"]*\)".*/\1/p' "$FILE")
    inactive=$(${pkgs.gnused}/bin/sed -n 's/^[[:space:]]*inactive_border = "\([^"]*\)".*/\1/p' "$FILE")
    if [ -n "$c1" ] && [ -n "$c2" ] && [ -n "$inactive" ]; then
      ${pkgs.hyprland}/bin/hyprctl --batch "keyword general:col.active_border $c1 $c2 45deg ; keyword general:col.inactive_border $inactive" >/dev/null 2>&1 || true
    fi
  '';
in
{
  options.my.home.desktop.compositors.hyprland = {
    enable = lib.mkEnableOption "Hyprland user compositor configuration";
  };

  config = lib.mkIf cfg.enable {
    wayland.windowManager.hyprland = {
      enable = true;
      configType = "lua";
      systemd.enable = false;

      plugins = [
        pkgs.hyprcapture
      ];

      extraLuaFiles = {
        defaults = {
          content = pkgs.writeText "hyprland-defaults.lua" ''
            return {
            	terminal = "${defaults.terminal}",
            	fileManager = "${defaults.fileManager}",
            	menu = "${defaults.launcher}",
            	browser = "${defaults.browser}",
            	locker = "${defaults.locker}",
            	toggleBar = "${defaults.toggleBarCmd}",
            }
          '';
          autoLoad = false;
        };

        input = {
          content = ./input.lua;
          autoLoad = true;
        };

        keybinds = {
          content = ./keybinds.lua;
          autoLoad = true;
        };

        look = {
          content = ./look.lua;
          autoLoad = true;
        };

        monitor = {
          content = ./monitor.lua;
          autoLoad = true;
        };

        windows_and_workspaces = {
          content = ./windows_and_workspaces.lua;
          autoLoad = true;
        };

        hyprcapture = {
          content = ./hyprcapture.lua;
          autoLoad = true;
        };
      };
    };

    my.home.theme.matugen.targets.hyprland = {
      template = pkgs.writeText "matugen-hyprland.lua" ''
        return {
        	primary = "rgb({{ colors.primary.default.hex_stripped }})",
        	primary_container = "rgb({{ colors.primary_container.default.hex_stripped }})",
        	secondary = "rgb({{ colors.secondary.default.hex_stripped }})",
        	background = "rgb({{ colors.background.default.hex_stripped }})",
        	surface = "rgb({{ colors.surface.default.hex_stripped }})",
        	foreground = "rgb({{ colors.on_surface.default.hex_stripped }})",
        	outline = "rgb({{ colors.outline.default.hex_stripped }})",
        	active_border_1 = "rgba({{ colors.primary.default.hex_stripped }}ee)",
        	active_border_2 = "rgba({{ colors.secondary.default.hex_stripped }}ee)",
        	inactive_border = "rgba({{ colors.outline.default.hex_stripped }}aa)",
        }
      '';
      outputPath = "${matugenDir}/hyprland.lua";
      fallback = ''
        return {
        	primary = "rgb(89b4fa)",
        	primary_container = "rgb(45475a)",
        	secondary = "rgb(94e2d5)",
        	background = "rgb(11111b)",
        	surface = "rgb(1e1e2e)",
        	foreground = "rgb(cdd6f4)",
        	outline = "rgb(585b70)",
        	active_border_1 = "rgba(89b4faee)",
        	active_border_2 = "rgba(94e2d5ee)",
        	inactive_border = "rgba(585b70aa)",
        }
      '';
    };

    systemd.user.paths.hyprland-theme = {
      Unit = {
        Description = "Watch Matugen Hyprland color changes";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Path = {
        PathChanged = "${matugenDir}/hyprland.lua";
        Unit = "hyprland-theme.service";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    systemd.user.services.hyprland-theme = {
      Unit = {
        Description = "Apply Hyprland border colors without full reload";
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${applyHyprColors}";
      };
    };
  };
}
