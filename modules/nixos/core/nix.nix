{ config, lib, ... }:

let
  cfg = config.my.nixos.core.nix;
in
{
  options.my.nixos.core.nix = {
    enable = lib.mkEnableOption "Nix flakes and nixpkgs defaults";

    allowUnfree = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Allow unfree packages in nixpkgs.";
    };
  };

  config = lib.mkIf cfg.enable {
    nix = {
      settings = {
        experimental-features = [
          "nix-command"
          "flakes"
        ];
        auto-optimise-store = true;
      };

      gc = {
        automatic = true;
        dates = "weekly";
        options = "--delete-older-than 14d";
      };
    };

    nixpkgs.config.allowUnfree = cfg.allowUnfree;
  };
}
