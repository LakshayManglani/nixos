{ config, lib, ... }:

let
  cfg = config.my.nixos.desktop.displayManager;
in
{
  options.my.nixos.desktop.displayManager = {
    enable = lib.mkEnableOption "greetd + ReGreet graphical login manager";
  };

  config = lib.mkIf cfg.enable {
    services.greetd.enable = true;
    services.displayManager.regreet.enable = true;
  };
}
