{ config, lib, ... }:

let
  cfg = config.my.nixos.core.security;
in
{
  options.my.nixos.core.security = {
    enable = lib.mkEnableOption "sudo and SSH security defaults";

    openssh.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable OpenSSH daemon.";
    };
  };

  config = lib.mkIf cfg.enable {
    security.sudo.wheelNeedsPassword = true;
    services.openssh.enable = cfg.openssh.enable;
  };
}
