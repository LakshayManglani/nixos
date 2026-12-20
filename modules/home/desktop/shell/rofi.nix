{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.desktop.shell.rofi;
  defaults = config.my.home.desktop.defaults;
  matugenDir = config.my.home.theme.matugen.cacheDir;
in
{
  options.my.home.desktop.shell.rofi = {
    enable = lib.mkEnableOption "Rofi menu and wallpaper picker theme";
  };

  config = lib.mkIf cfg.enable {
    programs.rofi.enable = true;

    my.home.theme.matugen.targets.rofi = {
      template = pkgs.writeText "matugen-rofi.rasi" ''
        * {
            bg: {{ colors.surface.default.hex }}a6;
            bg-alt: {{ colors.surface_container.default.hex }}99;
            fg: {{ colors.on_surface.default.hex }};
            primary: {{ colors.primary.default.hex }};
            on-primary: {{ colors.on_primary.default.hex }};
            secondary: {{ colors.secondary.default.hex }};
            outline: {{ colors.outline.default.hex }};
        }
      '';
      outputPath = "${matugenDir}/rofi.rasi";
      fallback = ''
        * {
            bg: #1e1e2ea6;
            bg-alt: #18182599;
            fg: #cdd6f4;
            primary: #89b4fa;
            on-primary: #11111b;
            secondary: #94e2d5;
            outline: #585b70;
        }
      '';
    };

    xdg.configFile."rofi/wallpaper.rasi".text = ''
      @import "${matugenDir}/rofi.rasi"

      configuration {
        show-icons: true;
      }

      * {
        font: "${defaults.font.monospace} 11";
        background-color: transparent;
        text-color: @fg;
      }

      window {
        width: 900px;
        border: 2px solid;
        border-color: @primary;
        border-radius: 14px;
        background-color: @bg;
        padding: 16px;
      }

      mainbox {
        spacing: 14px;
        children: [ "inputbar", "listview" ];
      }

      inputbar {
        background-color: @bg-alt;
        border: 1px solid;
        border-color: @outline;
        border-radius: 10px;
        padding: 10px 14px;
        spacing: 10px;
        children: [ "prompt", "entry" ];
      }

      prompt {
        text-color: @primary;
      }

      entry {
        placeholder: "Search wallpapers...";
        placeholder-color: @outline;
      }

      listview {
        columns: 3;
        lines: 3;
        spacing: 12px;
        fixed-height: true;
        fixed-columns: true;
        scrollbar: false;
      }

      element {
        orientation: vertical;
        padding: 10px;
        spacing: 8px;
        border-radius: 10px;
        background-color: @bg-alt;
      }

      element selected.normal {
        background-color: @primary;
        text-color: @on-primary;
      }

      element-icon {
        size: 180px;
        horizontal-align: 0.5;
      }

      element-text {
        horizontal-align: 0.5;
        vertical-align: 0.5;
        text-color: inherit;
      }
    '';
  };
}
