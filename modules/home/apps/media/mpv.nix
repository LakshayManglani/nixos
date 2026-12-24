{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.media.mpv;
  defaults = config.my.home.desktop.defaults;
in
{
  options.my.home.apps.media.mpv = {
    enable = lib.mkEnableOption "mpv Wayland media player with VA-API hardware decoding and MPRIS";
  };

  config = lib.mkIf cfg.enable {
    programs.mpv = {
      enable = true;

      scripts = [
        pkgs.mpvScripts.mpris
      ];

      config = {
        # Hardware video decode (uses Intel UHD 620 iHD VA-API, falls back safely)
        hwdec = "auto-safe";
        vo = "gpu";
        gpu-context = "wayland";
        ao = "pipewire";

        # Everyday UX
        save-position-on-quit = true;
        keep-open = true;
        osd-font = defaults.font.monospace;
      };
    };

    xdg.mimeApps.defaultApplications = {
      "video/mp4" = [ "mpv.desktop" ];
      "video/x-matroska" = [ "mpv.desktop" ];
      "video/webm" = [ "mpv.desktop" ];
      "video/quicktime" = [ "mpv.desktop" ];
      "video/x-msvideo" = [ "mpv.desktop" ];
      "video/mpeg" = [ "mpv.desktop" ];
    };
  };
}
