{ config, lib, ... }:

let
  cfg = config.my.home.shell.direnv;
in
{
  options.my.home.shell.direnv = {
    enable = lib.mkEnableOption "direnv with nix-direnv for automatic per-project devShells";
  };

  config = lib.mkIf cfg.enable {
    programs.direnv = {
      enable = true;
      enableBashIntegration = true;
      nix-direnv.enable = true;
    };
  };
}
