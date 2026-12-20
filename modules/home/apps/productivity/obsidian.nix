{ config, lib, ... }:

let
  cfg = config.my.home.apps.productivity.obsidian;
in
{
  options.my.home.apps.productivity.obsidian = {
    enable = lib.mkEnableOption "Obsidian knowledge base";
  };

  config = lib.mkIf cfg.enable {
    programs.obsidian.enable = true;
  };
}
