{ config, lib, ... }:

let
  cfg = config.my.home.shell.nixvim;
in
{
  options.my.home.shell.nixvim = {
    enable = lib.mkEnableOption "Nixvim Neovim configuration";
  };

  config = lib.mkIf cfg.enable {
    programs.nixvim = {
      enable = true;
      imports = [
        ./config.nix
        ./keymaps.nix
      ];
    };
  };
}
