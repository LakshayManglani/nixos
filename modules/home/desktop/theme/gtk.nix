{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.theme.gtk;
  defaults = config.my.home.desktop.defaults;
  matugenDir = config.my.home.theme.matugen.cacheDir;
in
{
  options.my.home.theme.gtk = {
    enable = lib.mkEnableOption "GTK 3/4 theme and Matugen CSS integration";
  };

  config = lib.mkIf cfg.enable {
    gtk = {
      enable = true;
      colorScheme = "dark";

      theme = {
        name = "adw-gtk3-dark";
        package = pkgs.adw-gtk3;
      };

      font = {
        name = defaults.font.monospace;
        size = defaults.font.size;
      };

      gtk3.extraCss = ''
        @import url("file://${matugenDir}/gtk.css");
      '';

      gtk4.extraCss = ''
        @import url("file://${matugenDir}/gtk.css");
      '';
    };

    my.home.theme.matugen.targets.gtk = {
      template = pkgs.writeText "matugen-gtk.css" ''
        @define-color accent_color {{ colors.primary.default.hex }};
        @define-color accent_bg_color {{ colors.primary.default.hex }};
        @define-color accent_fg_color {{ colors.on_primary.default.hex }};

        @define-color window_bg_color {{ colors.surface.default.hex }};
        @define-color window_fg_color {{ colors.on_surface.default.hex }};

        @define-color view_bg_color {{ colors.surface_container_lowest.default.hex }};
        @define-color view_fg_color {{ colors.on_surface.default.hex }};

        @define-color headerbar_bg_color {{ colors.surface_container.default.hex }};
        @define-color headerbar_fg_color {{ colors.on_surface.default.hex }};
        @define-color headerbar_border_color {{ colors.outline_variant.default.hex }};

        @define-color sidebar_bg_color {{ colors.surface_container_low.default.hex }};
        @define-color sidebar_fg_color {{ colors.on_surface.default.hex }};

        @define-color card_bg_color {{ colors.surface_container_low.default.hex }};
        @define-color card_fg_color {{ colors.on_surface.default.hex }};

        @define-color popover_bg_color {{ colors.surface_container.default.hex }};
        @define-color popover_fg_color {{ colors.on_surface.default.hex }};

        @define-color dialog_bg_color {{ colors.surface_container.default.hex }};
        @define-color dialog_fg_color {{ colors.on_surface.default.hex }};

        @define-color destructive_color {{ colors.error.default.hex }};
        @define-color destructive_bg_color {{ colors.error.default.hex }};
        @define-color destructive_fg_color {{ colors.on_error.default.hex }};

        /* GTK3 / Chromium-Brave compatibility aliases */
        @define-color theme_bg_color {{ colors.surface.default.hex }};
        @define-color theme_fg_color {{ colors.on_surface.default.hex }};
        @define-color theme_base_color {{ colors.surface_container_lowest.default.hex }};
        @define-color theme_text_color {{ colors.on_surface.default.hex }};
        @define-color theme_selected_bg_color {{ colors.primary.default.hex }};
        @define-color theme_selected_fg_color {{ colors.on_primary.default.hex }};
        @define-color insensitive_bg_color {{ colors.surface_container.default.hex }};
        @define-color insensitive_fg_color {{ colors.outline.default.hex }};
        @define-color borders {{ colors.outline_variant.default.hex }};
      '';
      outputPath = "${matugenDir}/gtk.css";
      fallback = ''
        @define-color accent_color #89b4fa;
        @define-color accent_bg_color #89b4fa;
        @define-color accent_fg_color #11111b;
        @define-color window_bg_color #1e1e2e;
        @define-color window_fg_color #cdd6f4;
        @define-color view_bg_color #11111b;
        @define-color view_fg_color #cdd6f4;
        @define-color headerbar_bg_color #181825;
        @define-color headerbar_fg_color #cdd6f4;
        @define-color headerbar_border_color #313244;
        @define-color sidebar_bg_color #181825;
        @define-color sidebar_fg_color #cdd6f4;
        @define-color card_bg_color #181825;
        @define-color card_fg_color #cdd6f4;
        @define-color popover_bg_color #181825;
        @define-color popover_fg_color #cdd6f4;
        @define-color dialog_bg_color #181825;
        @define-color dialog_fg_color #cdd6f4;
        @define-color destructive_color #f38ba8;
        @define-color destructive_bg_color #f38ba8;
        @define-color destructive_fg_color #11111b;
        @define-color theme_bg_color #1e1e2e;
        @define-color theme_fg_color #cdd6f4;
        @define-color theme_base_color #11111b;
        @define-color theme_text_color #cdd6f4;
        @define-color theme_selected_bg_color #89b4fa;
        @define-color theme_selected_fg_color #11111b;
        @define-color insensitive_bg_color #181825;
        @define-color insensitive_fg_color #585b70;
        @define-color borders #313244;
      '';
    };
  };
}
