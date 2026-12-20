{ config, lib, ... }:

let
  cfg = config.my.nixos.hardware.keyd;
in
{
  options.my.nixos.hardware.keyd = {
    enable = lib.mkEnableOption "keyd keyboard remapping daemon";

    metaTapKey = lib.mkOption {
      type = lib.types.str;
      default = "f13";
      description = "Virtual key emitted when Meta is tapped without chords (used for modal WM triggers).";
    };
  };

  config = lib.mkIf cfg.enable {
    services.keyd = {
      enable = true;

      keyboards.default = {
        ids = [ "*" ];

        settings = {
          main = {
            capslock = "esc";
            leftmeta = "overload(meta, ${cfg.metaTapKey})";
            rightmeta = "overload(meta, ${cfg.metaTapKey})";
          };
          shift = {
            capslock = "capslock";
          };
        };
      };
    };
  };
}
