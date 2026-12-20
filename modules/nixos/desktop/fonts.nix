{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.nixos.desktop.fonts;
in
{
  options.my.nixos.desktop.fonts = {
    enable = lib.mkEnableOption "system Nerd Fonts and fontconfig defaults";

    monospace = lib.mkOption {
      type = lib.types.str;
      default = "BigBlueTermPlus Nerd Font Mono";
      description = "Default monospace font family.";
    };

    sansSerif = lib.mkOption {
      type = lib.types.str;
      default = "BigBlueTermPlus Nerd Font";
      description = "Default sans-serif font family.";
    };

    serif = lib.mkOption {
      type = lib.types.str;
      default = "BigBlueTermPlus Nerd Font";
      description = "Default serif font family.";
    };
  };

  config = lib.mkIf cfg.enable {
    fonts = {
      packages = with pkgs; [
        nerd-fonts.bigblue-terminal
      ];

      fontconfig = {
        defaultFonts = {
          monospace = [ cfg.monospace ];
          sansSerif = [ cfg.sansSerif ];
          serif = [ cfg.serif ];
        };
      };
    };
  };
}
