{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.shell.cliTools;
in
{
  options.my.home.shell.cliTools = {
    enable = lib.mkEnableOption "baseline CLI utilities (archives, clipboard, notifications, bluetooth TUI)";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      unzip
      zip
      p7zip
      bluetui
      wl-clipboard
      libnotify
      nodejs_26
      btop
    ];
  };
}
