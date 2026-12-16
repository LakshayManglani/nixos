{ pkgs, ... }:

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
}
