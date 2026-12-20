{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.theme.qt;
  matugenDir = config.my.home.theme.matugen.cacheDir;
in
{
  options.my.home.theme.qt = {
    enable = lib.mkEnableOption "Qt5/Qt6 qtct theme and Matugen palette integration";
  };

  config = lib.mkIf cfg.enable {
    qt = {
      enable = true;
      platformTheme.name = "qtct";
      style.name = "fusion";

      qt5ctSettings = {
        Appearance = {
          style = "Fusion";
          custom_palette = true;
          color_scheme_path = "${matugenDir}/qtct.conf";
          standard_dialogs = "xdgdesktopportal";
        };
      };

      qt6ctSettings = {
        Appearance = {
          style = "Fusion";
          custom_palette = true;
          color_scheme_path = "${matugenDir}/qtct.conf";
          standard_dialogs = "xdgdesktopportal";
        };
      };
    };

    my.home.theme.matugen.targets.qtct = {
      template = pkgs.writeText "matugen-qtct.conf" ''
        [ColorScheme]
        active_colors=#ff{{ colors.on_surface.default.hex_stripped }}, #ff{{ colors.surface_container.default.hex_stripped }}, #ff{{ colors.surface_container_highest.default.hex_stripped }}, #ff{{ colors.surface_container_high.default.hex_stripped }}, #ff{{ colors.surface_container_lowest.default.hex_stripped }}, #ff{{ colors.outline_variant.default.hex_stripped }}, #ff{{ colors.on_surface.default.hex_stripped }}, #ff{{ colors.on_primary.default.hex_stripped }}, #ff{{ colors.on_surface.default.hex_stripped }}, #ff{{ colors.surface_container_low.default.hex_stripped }}, #ff{{ colors.surface.default.hex_stripped }}, #ff{{ colors.shadow.default.hex_stripped }}, #ff{{ colors.primary.default.hex_stripped }}, #ff{{ colors.on_primary.default.hex_stripped }}, #ff{{ colors.primary.default.hex_stripped }}, #ff{{ colors.secondary.default.hex_stripped }}, #ff{{ colors.surface_container.default.hex_stripped }}, #ff{{ colors.surface_container_high.default.hex_stripped }}, #ff{{ colors.on_surface.default.hex_stripped }}, #ff{{ colors.on_surface_variant.default.hex_stripped }}, #ff{{ colors.primary.default.hex_stripped }}
        inactive_colors=#ff{{ colors.on_surface_variant.default.hex_stripped }}, #ff{{ colors.surface_container.default.hex_stripped }}, #ff{{ colors.surface_container_highest.default.hex_stripped }}, #ff{{ colors.surface_container_high.default.hex_stripped }}, #ff{{ colors.surface_container_lowest.default.hex_stripped }}, #ff{{ colors.outline_variant.default.hex_stripped }}, #ff{{ colors.on_surface.default.hex_stripped }}, #ff{{ colors.on_primary.default.hex_stripped }}, #ff{{ colors.on_surface_variant.default.hex_stripped }}, #ff{{ colors.surface_container_low.default.hex_stripped }}, #ff{{ colors.surface.default.hex_stripped }}, #ff{{ colors.shadow.default.hex_stripped }}, #ff{{ colors.surface_container_highest.default.hex_stripped }}, #ff{{ colors.on_surface.default.hex_stripped }}, #ff{{ colors.primary.default.hex_stripped }}, #ff{{ colors.secondary.default.hex_stripped }}, #ff{{ colors.surface_container.default.hex_stripped }}, #ff{{ colors.surface_container_high.default.hex_stripped }}, #ff{{ colors.on_surface.default.hex_stripped }}, #ff{{ colors.on_surface_variant.default.hex_stripped }}, #ff{{ colors.primary.default.hex_stripped }}
        disabled_colors=#ff{{ colors.outline.default.hex_stripped }}, #ff{{ colors.surface_container.default.hex_stripped }}, #ff{{ colors.surface_container_highest.default.hex_stripped }}, #ff{{ colors.surface_container_high.default.hex_stripped }}, #ff{{ colors.surface_container_lowest.default.hex_stripped }}, #ff{{ colors.outline_variant.default.hex_stripped }}, #ff{{ colors.outline.default.hex_stripped }}, #ff{{ colors.on_primary.default.hex_stripped }}, #ff{{ colors.outline.default.hex_stripped }}, #ff{{ colors.surface_container_low.default.hex_stripped }}, #ff{{ colors.surface.default.hex_stripped }}, #ff{{ colors.shadow.default.hex_stripped }}, #ff{{ colors.surface_container_highest.default.hex_stripped }}, #ff{{ colors.outline.default.hex_stripped }}, #ff{{ colors.outline.default.hex_stripped }}, #ff{{ colors.outline.default.hex_stripped }}, #ff{{ colors.surface_container.default.hex_stripped }}, #ff{{ colors.surface_container_high.default.hex_stripped }}, #ff{{ colors.outline.default.hex_stripped }}, #ff{{ colors.outline.default.hex_stripped }}, #ff{{ colors.outline.default.hex_stripped }}
      '';
      outputPath = "${matugenDir}/qtct.conf";
      fallback = ''
        [ColorScheme]
        active_colors=#ffcdd6f4, #ff181825, #ff313244, #ff313244, #ff11111b, #ff45475a, #ffcdd6f4, #ff11111b, #ffcdd6f4, #ff181825, #ff1e1e2e, #ff000000, #ff89b4fa, #ff11111b, #ff89b4fa, #ff94e2d5, #ff181825, #ff313244, #ffcdd6f4, #ffa6adc8, #ff89b4fa
        inactive_colors=#ffa6adc8, #ff181825, #ff313244, #ff313244, #ff11111b, #ff45475a, #ffcdd6f4, #ff11111b, #ffa6adc8, #ff181825, #ff1e1e2e, #ff000000, #ff313244, #ffcdd6f4, #ff89b4fa, #ff94e2d5, #ff181825, #ff313244, #ffcdd6f4, #ffa6adc8, #ff89b4fa
        disabled_colors=#ff585b70, #ff181825, #ff313244, #ff313244, #ff11111b, #ff45475a, #ff585b70, #ff11111b, #ff585b70, #ff181825, #ff1e1e2e, #ff000000, #ff313244, #ff585b70, #ff585b70, #ff585b70, #ff181825, #ff313244, #ff585b70, #ff585b70, #ff585b70
      '';
    };
  };
}
