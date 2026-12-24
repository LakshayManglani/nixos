{ config, lib, ... }:

let
  cfg = config.my.home.desktop.defaults;
in
{
  options.my.home.desktop.defaults = {
    compositor = lib.mkOption {
      type = lib.types.enum [
        "hyprland"
        "mango"
        "niri"
        "none"
      ];
      default = "hyprland";
      description = "Active Wayland compositor used by desktop shell integrations.";
    };

    terminal = lib.mkOption {
      type = lib.types.str;
      default = "ghostty";
      description = "Default terminal command.";
    };

    browser = lib.mkOption {
      type = lib.types.str;
      default = "brave";
      description = "Default web browser command.";
    };

    browserDesktop = lib.mkOption {
      type = lib.types.str;
      default = "brave-browser.desktop";
      description = "Desktop entry for default web browser MIME associations.";
    };

    fileManager = lib.mkOption {
      type = lib.types.str;
      default = "nemo";
      description = "Default GUI file manager command.";
    };

    fileManagerDesktop = lib.mkOption {
      type = lib.types.str;
      default = "nemo.desktop";
      description = "Desktop entry for default directory MIME associations.";
    };

    launcher = lib.mkOption {
      type = lib.types.str;
      default = "hyprlauncher";
      description = "Default application launcher command.";
    };

    locker = lib.mkOption {
      type = lib.types.str;
      default = "hyprlock";
      description = "Default screen locker command.";
    };

    dpmsOffCmd = lib.mkOption {
      type = lib.types.str;
      default = "hyprctl dispatch dpms off";
      description = "Command used by idle daemon to turn displays off.";
    };

    dpmsOnCmd = lib.mkOption {
      type = lib.types.str;
      default = "hyprctl dispatch dpms on";
      description = "Command used by idle daemon to turn displays on.";
    };

    toggleBarCmd = lib.mkOption {
      type = lib.types.str;
      default = "";
      description = "Command used by compositors to toggle status bar visibility.";
    };

    font = {
      monospace = lib.mkOption {
        type = lib.types.str;
        default = "BigBlueTermPlus Nerd Font Mono";
        description = "Default monospace font family across UI modules.";
      };

      sans = lib.mkOption {
        type = lib.types.str;
        default = "BigBlueTermPlus Nerd Font";
        description = "Default sans-serif font family across UI modules.";
      };

      size = lib.mkOption {
        type = lib.types.int;
        default = 12;
        description = "Default UI font size.";
      };
    };
  };

  config = {
    xsession.preferStatusNotifierItems = lib.mkIf (cfg.compositor != "none") true;
  };
}
