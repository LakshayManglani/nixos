{
  config,
  lib,
  pkgs,
  ...
}:

let
  tomlFormat = pkgs.formats.toml { };
  matugenCacheDir = "${config.xdg.cacheHome}/matugen";
  hyprConfigDir = "${config.xdg.configHome}/hypr";

  matugenConfig = tomlFormat.generate "matugen-config.toml" {
    config = {
      version_check = false;
    };

    templates = {
      hyprland = {
        input_path = "${./templates/hyprland.lua}";
        output_path = "${matugenCacheDir}/hyprland.lua";
        post_hook = "hyprctl reload || true";
      };

      waybar = {
        input_path = "${./templates/waybar.css}";
        output_path = "${matugenCacheDir}/waybar.css";
        post_hook = "pkill -SIGUSR2 -x .waybar-wrapped || pkill -SIGUSR2 -x waybar || true";
      };

      mako = {
        input_path = "${./templates/mako.conf}";
        output_path = "${matugenCacheDir}/mako.conf";
        post_hook = "makoctl reload || true";
      };

      hyprlock = {
        input_path = "${./templates/hyprlock.conf}";
        output_path = "${matugenCacheDir}/hyprlock.conf";
      };

      hyprtoolkit = {
        input_path = "${./templates/hyprtoolkit.conf}";
        output_path = "${hyprConfigDir}/hyprtoolkit.conf";
        post_hook = "systemctl --user restart hyprlauncher || true";
      };

      ghostty = {
        input_path = "${./templates/ghostty}";
        output_path = "${matugenCacheDir}/ghostty";
        post_hook = "pkill -SIGUSR2 -x .ghostty-wrappe || pkill -SIGUSR2 -x ghostty || true";
      };

      gtk = {
        input_path = "${./templates/gtk.css}";
        output_path = "${matugenCacheDir}/gtk.css";
      };

      qtct = {
        input_path = "${./templates/qtct.conf}";
        output_path = "${matugenCacheDir}/qtct.conf";
      };
    };
  };
in
{
  home.packages = with pkgs; [
    matugen
  ];

  xdg.configFile."matugen/config.toml".source = matugenConfig;

  # Seed default color files only if missing so apps do not error before the first matugen run.
  home.activation.initMatugenCache = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${matugenCacheDir}" "${hyprConfigDir}"

    if [ ! -f "${matugenCacheDir}/hyprland.lua" ]; then
      cat > "${matugenCacheDir}/hyprland.lua" <<'EOF'
    return {
    	primary = "rgb(89b4fa)",
    	primary_container = "rgb(45475a)",
    	secondary = "rgb(94e2d5)",
    	background = "rgb(11111b)",
    	surface = "rgb(1e1e2e)",
    	foreground = "rgb(cdd6f4)",
    	outline = "rgb(585b70)",
    	active_border_1 = "rgba(89b4faee)",
    	active_border_2 = "rgba(94e2d5ee)",
    	inactive_border = "rgba(585b70aa)",
    }
    EOF
    fi

    if [ ! -f "${matugenCacheDir}/waybar.css" ]; then
      cat > "${matugenCacheDir}/waybar.css" <<'EOF'
    @define-color background #11111b;
    @define-color surface #1e1e2e;
    @define-color surface_container #181825;
    @define-color surface_container_high #313244;
    @define-color primary #89b4fa;
    @define-color on_primary #11111b;
    @define-color primary_container #45475a;
    @define-color secondary #94e2d5;
    @define-color on_surface #cdd6f4;
    @define-color outline #585b70;
    @define-color error #f38ba8;
    EOF
    fi

    if [ ! -f "${matugenCacheDir}/mako.conf" ]; then
      cat > "${matugenCacheDir}/mako.conf" <<'EOF'
    background-color=#181825
    text-color=#cdd6f4
    border-color=#89b4fa
    progress-color=over #45475a
    EOF
    fi

    if [ ! -f "${matugenCacheDir}/hyprlock.conf" ]; then
      cat > "${matugenCacheDir}/hyprlock.conf" <<'EOF'
    $primary = rgb(89b4fa)
    $secondary = rgb(94e2d5)
    $surface = rgb(1e1e2e)
    $on_surface = rgb(cdd6f4)
    $outline = rgb(585b70)
    $error = rgb(f38ba8)
    EOF
    fi

    if [ ! -f "${hyprConfigDir}/hyprtoolkit.conf" ]; then
      cat > "${hyprConfigDir}/hyprtoolkit.conf" <<'EOF'
    background = 0xFF11111b
    base = 0xFF1e1e2e
    alternate_base = 0xFF181825
    text = 0xFFcdd6f4
    bright_text = 0xFF89b4fa
    accent = 0xFF89b4fa
    accent_secondary = 0xFF94e2d5

    font_family = BigBlueTermPlus Nerd Font
    font_family_monospace = BigBlueTermPlus Nerd Font Mono
    EOF
    fi

    if [ ! -f "${matugenCacheDir}/ghostty" ]; then
      cat > "${matugenCacheDir}/ghostty" <<'EOF'
    background = #1e1e2e
    foreground = #cdd6f4
    cursor-color = #89b4fa
    selection-foreground = #cdd6f4
    selection-background = #313244
    EOF
    fi

    if [ ! -f "${matugenCacheDir}/gtk.css" ]; then
      cat > "${matugenCacheDir}/gtk.css" <<'EOF'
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
    EOF
    fi

    if [ ! -f "${matugenCacheDir}/qtct.conf" ]; then
      cat > "${matugenCacheDir}/qtct.conf" <<'EOF'
    [ColorScheme]
    active_colors=#ffcdd6f4, #ff181825, #ff313244, #ff313244, #ff11111b, #ff45475a, #ffcdd6f4, #ff11111b, #ffcdd6f4, #ff181825, #ff1e1e2e, #ff000000, #ff89b4fa, #ff11111b, #ff89b4fa, #ff94e2d5, #ff181825, #ff313244, #ffcdd6f4, #ffa6adc8, #ff89b4fa
    inactive_colors=#ffa6adc8, #ff181825, #ff313244, #ff313244, #ff11111b, #ff45475a, #ffcdd6f4, #ff11111b, #ffa6adc8, #ff181825, #ff1e1e2e, #ff000000, #ff313244, #ffcdd6f4, #ff89b4fa, #ff94e2d5, #ff181825, #ff313244, #ffcdd6f4, #ffa6adc8, #ff89b4fa
    disabled_colors=#ff585b70, #ff181825, #ff313244, #ff313244, #ff11111b, #ff45475a, #ff585b70, #ff11111b, #ff585b70, #ff181825, #ff1e1e2e, #ff000000, #ff313244, #ff585b70, #ff585b70, #ff585b70, #ff181825, #ff313244, #ff585b70, #ff585b70, #ff585b70
    EOF
    fi
  '';
}
