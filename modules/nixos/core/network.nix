{ config, lib, ... }:

let
  cfg = config.my.nixos.core.network;
in
{
  options.my.nixos.core.network = {
    enable = lib.mkEnableOption "NetworkManager and networking defaults";

    firewall = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to enable the NixOS firewall.";
    };
  };

  config = lib.mkIf cfg.enable {
    networking.networkmanager.enable = true;
    networking.firewall.enable = cfg.firewall;
  };
}
