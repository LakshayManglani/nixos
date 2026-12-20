{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.theme.wallr;
  yamlFormat = pkgs.formats.yaml { };
  matugenCacheDir = config.my.home.theme.matugen.cacheDir;
  wallrThumbDir = "${config.xdg.cacheHome}/wallr/rofi-thumbs";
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
in
{
  options.my.home.theme.wallr = {
    enable = lib.mkEnableOption "wallr wallpaper daemon and wallpaper-picker";
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      pkgs.wallr
      wallpaperPicker
    ];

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

    home.activation.initWallrDirs = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      mkdir -p "${wallrThumbDir}" "$HOME/Pictures/wallpapers" "$HOME/Videos/wallpapers"
    '';
  };
}
