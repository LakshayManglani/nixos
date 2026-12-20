{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.apps.ai.antigravity;
in
{
  options.my.home.apps.ai.antigravity = {
    enable = lib.mkEnableOption "Antigravity CLI";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      antigravity-cli
    ];
  };
}
