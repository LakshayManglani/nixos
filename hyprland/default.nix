{ config, pkgs, ... }:

let
  applyHyprColors = pkgs.writeShellScript "apply-hyprland-colors" ''
    FILE="${config.xdg.cacheHome}/matugen/hyprland.lua"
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
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    systemd.enable = false;

    plugins = [
      pkgs.hyprcapture
    ];

    extraLuaFiles = {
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

  systemd.user.paths.hyprland-theme = {
    Unit = {
      Description = "Watch Matugen Hyprland color changes";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };
    Path = {
      PathChanged = "${config.xdg.cacheHome}/matugen/hyprland.lua";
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
}
