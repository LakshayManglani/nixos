{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.files.nemo;
in
{
  options.my.home.apps.files.nemo = {
    enable = lib.mkEnableOption "Nemo GUI file manager and archive roller";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      nemo-with-extensions
      file-roller
    ];
  };
}
