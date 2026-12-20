{ config, lib, ... }:

let
  cfg = config.my.home.core.mime;
  defaults = config.my.home.desktop.defaults;
in
{
  options.my.home.core.mime = {
    enable = lib.mkEnableOption "XDG MIME default application associations";
  };

  config = lib.mkIf cfg.enable {
    xdg.mimeApps = {
      enable = true;

      defaultApplications =
        lib.optionalAttrs (defaults.browserDesktop != "") {
          "text/html" = [ defaults.browserDesktop ];
          "x-scheme-handler/http" = [ defaults.browserDesktop ];
          "x-scheme-handler/https" = [ defaults.browserDesktop ];
        }
        // lib.optionalAttrs (defaults.fileManagerDesktop != "") {
          "inode/directory" = [ defaults.fileManagerDesktop ];
        };
    };
  };
}
