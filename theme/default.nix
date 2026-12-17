{
  config,
  lib,
  pkgs,
  ...
}:

let
  tomlFormat = pkgs.formats.toml { };
  yamlFormat = pkgs.formats.yaml { };
  matugenCacheDir = "${config.xdg.cacheHome}/matugen";
  wallrThumbDir = "${config.xdg.cacheHome}/wallr/rofi-thumbs";
  hyprConfigDir = "${config.xdg.configHome}/hypr";
  rofiThemePath = "${config.xdg.configHome}/rofi/wallpaper.rasi";

  wallpaperPicker = pkgs.writeShellApplication {
    name = "wallpaper-picker";
    runtimeInputs = with pkgs; [
      coreutils
      ffmpeg
      findutils
      libnotify
      rofi
      wallr
    ];
    text = ''
      STATIC_DIR="$HOME/Pictures/wallpapers"
      LIVE_DIR="$HOME/Videos/wallpapers"
      CACHE_DIR="${matugenCacheDir}"
      THUMB_DIR="${wallrThumbDir}"
      CURRENT_FILE="$CACHE_DIR/current-wallpaper"

      mkdir -p "$STATIC_DIR" "$LIVE_DIR" "$CACHE_DIR" "$THUMB_DIR"

      mode="''${1:---static}"

      find_static() {
        find -L "$STATIC_DIR" -type f \
          \( -iname '*.png' -o -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.webp' -o -iname '*.gif' \) \
          -print0 2>/dev/null | sort -z
      }

      find_live() {
        find -L "$LIVE_DIR" -type f \
          \( -iname '*.mp4' -o -iname '*.mkv' -o -iname '*.webm' -o -iname '*.mov' -o -iname '*.avi' -o -iname '*.m4v' -o -iname '*.gif' \) \
          -print0 2>/dev/null | sort -z
      }

      thumb_for() {
        local src="$1"
        local ext="''${src##*.}"
        ext="''${ext,,}"
        case "$ext" in
          mp4|mkv|webm|mov|avi|m4v)
            local key thumb
            key="$(printf '%s' "$src" | sha256sum | cut -d' ' -f1)"
            thumb="$THUMB_DIR/$key.png"
            if [ ! -f "$thumb" ] || [ "$src" -nt "$thumb" ]; then
              ffmpeg -y -v error -ss 00:00:01 -i "$src" -frames:v 1 -vf "scale=480:-1" "$thumb" 2>/dev/null \
                || ffmpeg -y -v error -i "$src" -frames:v 1 -vf "scale=480:-1" "$thumb" 2>/dev/null \
                || true
            fi
            if [ -f "$thumb" ]; then
              printf '%s' "$thumb"
            else
              printf '%s' "$src"
            fi
            ;;
          *)
            printf '%s' "$src"
            ;;
        esac
      }

      selected=""
      case "$mode" in
        --static)
          mapfile -d $'\0' -t wallpapers < <(find_static)
          if [ "''${#wallpapers[@]}" -eq 0 ]; then
            notify-send "Wallpaper Picker" "No static wallpapers found in $STATIC_DIR"
            exit 1
          fi
          choice=$(
            for wp in "''${wallpapers[@]}"; do
              rel="''${wp#"$STATIC_DIR"/}"
              printf '%s\0icon\x1f%s\n' "$rel" "$wp"
            done | rofi -dmenu -i -show-icons -p "Static Wallpaper" -theme "${rofiThemePath}"
          ) || exit 0
          [ -z "$choice" ] && exit 0
          selected="$STATIC_DIR/$choice"
          ;;

        --live)
          mapfile -d $'\0' -t wallpapers < <(find_live)
          if [ "''${#wallpapers[@]}" -eq 0 ]; then
            notify-send "Live Wallpaper Picker" "No live wallpapers found in $LIVE_DIR"
            exit 1
          fi
          choice=$(
            for wp in "''${wallpapers[@]}"; do
              rel="''${wp#"$LIVE_DIR"/}"
              icon="$(thumb_for "$wp")"
              printf '%s\0icon\x1f%s\n' "$rel" "$icon"
            done | rofi -dmenu -i -show-icons -p "Live Wallpaper" -theme "${rofiThemePath}"
          ) || exit 0
          [ -z "$choice" ] && exit 0
          selected="$LIVE_DIR/$choice"
          ;;

        --random)
          mapfile -d $'\0' -t static_wps < <(find_static)
          mapfile -d $'\0' -t live_wps < <(find_live)
          wallpapers=("''${static_wps[@]}" "''${live_wps[@]}")
          if [ "''${#wallpapers[@]}" -eq 0 ]; then
            notify-send "Wallpaper Picker" "No wallpapers found in $STATIC_DIR or $LIVE_DIR"
            exit 1
          fi
          current=""
          [ -f "$CURRENT_FILE" ] && current="$(cat "$CURRENT_FILE")"
          if [ "''${#wallpapers[@]}" -gt 1 ] && [ -n "$current" ]; then
            candidates=()
            for wp in "''${wallpapers[@]}"; do
              [ "$wp" != "$current" ] && candidates+=("$wp")
            done
            if [ "''${#candidates[@]}" -gt 0 ]; then
              selected="''${candidates[RANDOM % ''${#candidates[@]}]}"
            fi
          fi
          [ -z "$selected" ] && selected="''${wallpapers[RANDOM % ''${#wallpapers[@]}]}"
          ;;

        *)
          echo "Usage: wallpaper-picker [--static|--live|--random]" >&2
          exit 2
          ;;
      esac

      if [ ! -f "$selected" ]; then
        notify-send "Wallpaper Picker" "File not found: $selected"
        exit 1
      fi

      printf '%s' "$selected" > "$CURRENT_FILE"
      wallr set "$selected" -e grow -o center -d 800ms
      icon="$(thumb_for "$selected")"
      notify-send -i "$icon" "Theme & Wallpaper Updated" "$(basename "$selected")"
    '';
  };

  wallrConfig = yamlFormat.generate "wallr-config.yaml" {
    wallpaper = {
      default = null;
      mode = "fill";
      loop_video = true;
      mute = true;
    };

    theme = {
      provider = "matugen";
    };

    matugen = {
      enabled = true;
      mode = "smart";
      scheme = "scheme-tonal-spot";
      contrast = 0;
      wait = true;
      args = [ ];
    };

    daemon = {
      auto_start = true;
      max_fps = 60;
    };

    video = {
      hw_decode = "auto";
      preferred_gpu = "auto";
      preload_frames = 2;
    };
  };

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

      rofi = {
        input_path = "${./templates/rofi.rasi}";
        output_path = "${matugenCacheDir}/rofi.rasi";
      };
    };
  };
in
{
  home.packages = with pkgs; [
    matugen
    wallr
    wallpaperPicker
  ];

  programs.rofi.enable = true;

  xdg.configFile."matugen/config.toml".source = matugenConfig;
  xdg.configFile."wallr/config.yaml".source = wallrConfig;

  systemd.user.services.wallr = {
    Unit = {
      Description = "wallr Wayland wallpaper daemon";
      ConditionEnvironment = "WAYLAND_DISPLAY";
      After = [ config.wayland.systemd.target ];
      PartOf = [ config.wayland.systemd.target ];
    };

    Service = {
      ExecStart = "${pkgs.wallr}/bin/wallr-daemon";
      ExecStartPost = "${pkgs.writeShellScript "wallr-restore-last" ''
        if [ -f "${matugenCacheDir}/current-wallpaper" ]; then
          wp="$(cat "${matugenCacheDir}/current-wallpaper")"
          if [ -f "$wp" ]; then
            sleep 0.4
            "${pkgs.wallr}/bin/wallr" set "$wp" --no-theme || true
          fi
        fi
      ''}";
      Environment = [
        "PATH=/etc/profiles/per-user/%u/bin:/run/current-system/sw/bin:/run/wrappers/bin"
      ];
      Restart = "on-failure";
      RestartSec = 3;
    };

    Install = {
      WantedBy = [ config.wayland.systemd.target ];
    };
  };

  xdg.configFile."rofi/wallpaper.rasi".text = ''
    @import "${matugenCacheDir}/rofi.rasi"

    configuration {
      show-icons: true;
    }

    * {
      font: "BigBlueTermPlus Nerd Font Mono 11";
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

  # Seed default color files and wallpaper directories if missing.
  home.activation.initMatugenCache = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    mkdir -p "${matugenCacheDir}" "${wallrThumbDir}" "${hyprConfigDir}" "$HOME/Pictures/wallpapers" "$HOME/Videos/wallpapers"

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
    background-color=#181825a6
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
    @define-color theme_bg_color #1e1e2e;
    @define-color theme_fg_color #cdd6f4;
    @define-color theme_base_color #11111b;
    @define-color theme_text_color #cdd6f4;
    @define-color theme_selected_bg_color #89b4fa;
    @define-color theme_selected_fg_color #11111b;
    @define-color insensitive_bg_color #181825;
    @define-color insensitive_fg_color #585b70;
    @define-color borders #313244;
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

    if [ ! -f "${matugenCacheDir}/rofi.rasi" ]; then
      cat > "${matugenCacheDir}/rofi.rasi" <<'EOF'
    * {
        bg: #1e1e2ea6;
        bg-alt: #18182599;
        fg: #cdd6f4;
        primary: #89b4fa;
        on-primary: #11111b;
        secondary: #94e2d5;
        outline: #585b70;
    }
    EOF
    fi
  '';
}
