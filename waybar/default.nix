{ ... }:

{
  programs.waybar = {
    enable = true;

    systemd.enable = true;

    settings = [
      {
        layer = "top";
        position = "top";

        modules-left = [
          "hyprland/workspaces"
        ];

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
  };
}
