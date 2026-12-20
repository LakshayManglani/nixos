{ config, lib, ... }:

let
  cfg = config.my.home.apps.terminals.kitty;
in
{
  options.my.home.apps.terminals.kitty = {
    enable = lib.mkEnableOption "Kitty terminal emulator";
  };

  config = lib.mkIf cfg.enable {
    programs.kitty.enable = true;
  };
}
