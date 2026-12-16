{ config, pkgs, ... }:

{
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
      # layer = "top";

      anchor = "top-right";

      max-visible = 5;

      markup = true;

      icons = true;

      actions = true;

      # Fallback colors overridden by Matugen include below
      background-color = "#000000";
      border-color = "#FFFFFF";
      include = "${config.xdg.cacheHome}/matugen/mako.conf";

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
}
