{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.shell.btop;
  matugenDir = config.my.home.theme.matugen.cacheDir;
in
{
  options.my.home.shell.btop = {
    enable = lib.mkEnableOption "btop system monitor with Matugen theming";

    companions.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Install companion CLI monitors (GPU, thermal, per-process net, disk) that fill btop gaps.";
    };
  };

  config = lib.mkIf cfg.enable {
    programs.btop = {
      enable = true;

      settings = {
        color_theme = "matugen";
        theme_background = false;
        truecolor = true;
        vim_keys = true;
        rounded_corners = true;
        graph_symbol = "braille";
        shown_boxes = "cpu mem net proc";
        update_ms = 2000;
        proc_sorting = "cpu lazy";
        show_gpu_info = "Auto";
        show_io_stat = true;
        show_battery = true;
        show_battery_watts = true;
      };
    };

    home.packages = lib.mkIf cfg.companions.enable (
      with pkgs;
      [
        nvtopPackages.intel
        s-tui
        bandwhich
        dust
        duf
      ]
    );

    xdg.configFile."btop/themes/matugen.theme".source =
      config.lib.file.mkOutOfStoreSymlink "${matugenDir}/btop.theme";

    my.home.theme.matugen.targets.btop = {
      template = pkgs.writeText "matugen-btop.theme" ''
        # Main background (empty = terminal default / transparent)
        theme[main_bg]=""

        # Main text & UI
        theme[main_fg]="{{ colors.on_surface.default.hex }}"
        theme[title]="{{ colors.on_surface.default.hex }}"
        theme[hi_fg]="{{ colors.primary.default.hex }}"
        theme[selected_bg]="{{ colors.primary_container.default.hex }}"
        theme[selected_fg]="{{ colors.on_surface.default.hex }}"
        theme[inactive_fg]="{{ colors.outline.default.hex }}"
        theme[proc_misc]="{{ colors.secondary.default.hex }}"

        # Box outlines & dividers
        theme[cpu_box]="{{ colors.primary.default.hex }}"
        theme[mem_box]="{{ colors.tertiary.default.hex }}"
        theme[net_box]="{{ colors.secondary.default.hex }}"
        theme[proc_box]="{{ colors.outline.default.hex }}"
        theme[div_line]="{{ colors.outline.default.hex }}"

        # Gradients
        theme[temp_start]="{{ colors.tertiary.default.hex }}"
        theme[temp_mid]="{{ colors.secondary.default.hex }}"
        theme[temp_end]="{{ colors.error.default.hex }}"

        theme[cpu_start]="{{ colors.tertiary.default.hex }}"
        theme[cpu_mid]="{{ colors.primary.default.hex }}"
        theme[cpu_end]="{{ colors.error.default.hex }}"

        theme[free_start]="{{ colors.surface_container_highest.default.hex }}"
        theme[free_mid]="{{ colors.outline.default.hex }}"
        theme[free_end]="{{ colors.on_surface.default.hex }}"

        theme[cached_start]="{{ colors.primary_container.default.hex }}"
        theme[cached_mid]="{{ colors.primary.default.hex }}"
        theme[cached_end]="{{ colors.tertiary.default.hex }}"

        theme[available_start]="{{ colors.secondary.default.hex }}"
        theme[available_mid]="{{ colors.tertiary.default.hex }}"
        theme[available_end]="{{ colors.primary.default.hex }}"

        theme[used_start]="{{ colors.primary.default.hex }}"
        theme[used_mid]="{{ colors.secondary.default.hex }}"
        theme[used_end]="{{ colors.error.default.hex }}"

        theme[download_start]="{{ colors.tertiary.default.hex }}"
        theme[download_mid]="{{ colors.primary.default.hex }}"
        theme[download_end]="{{ colors.secondary.default.hex }}"

        theme[upload_start]="{{ colors.primary_container.default.hex }}"
        theme[upload_mid]="{{ colors.secondary.default.hex }}"
        theme[upload_end]="{{ colors.error.default.hex }}"

        theme[process_start]="{{ colors.tertiary.default.hex }}"
        theme[process_mid]="{{ colors.primary.default.hex }}"
        theme[process_end]="{{ colors.error.default.hex }}"
      '';
      outputPath = "${matugenDir}/btop.theme";
      fallback = ''
        theme[main_bg]=""
        theme[main_fg]="#cdd6f4"
        theme[title]="#cdd6f4"
        theme[hi_fg]="#89b4fa"
        theme[selected_bg]="#45475a"
        theme[selected_fg]="#cdd6f4"
        theme[inactive_fg]="#585b70"
        theme[proc_misc]="#94e2d5"
        theme[cpu_box]="#89b4fa"
        theme[mem_box]="#94e2d5"
        theme[net_box]="#f9e2af"
        theme[proc_box]="#585b70"
        theme[div_line]="#585b70"
        theme[temp_start]="#94e2d5"
        theme[temp_mid]="#f9e2af"
        theme[temp_end]="#f38ba8"
        theme[cpu_start]="#94e2d5"
        theme[cpu_mid]="#89b4fa"
        theme[cpu_end]="#f38ba8"
        theme[free_start]="#313244"
        theme[free_mid]="#585b70"
        theme[free_end]="#cdd6f4"
        theme[cached_start]="#45475a"
        theme[cached_mid]="#89b4fa"
        theme[cached_end]="#94e2d5"
        theme[available_start]="#f9e2af"
        theme[available_mid]="#94e2d5"
        theme[available_end]="#89b4fa"
        theme[used_start]="#89b4fa"
        theme[used_mid]="#f9e2af"
        theme[used_end]="#f38ba8"
        theme[download_start]="#94e2d5"
        theme[download_mid]="#89b4fa"
        theme[download_end]="#f9e2af"
        theme[upload_start]="#45475a"
        theme[upload_mid]="#f9e2af"
        theme[upload_end]="#f38ba8"
        theme[process_start]="#94e2d5"
        theme[process_mid]="#89b4fa"
        theme[process_end]="#f38ba8"
      '';
    };

    systemd.user.paths.btop-theme = {
      Unit = {
        Description = "Watch Matugen btop theme changes";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Path = {
        PathChanged = "${matugenDir}/btop.theme";
        Unit = "btop-theme.service";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    systemd.user.services.btop-theme = {
      Unit = {
        Description = "Reload running btop instances on theme change";
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.writeShellScript "reload-btop-theme" ''
          ${pkgs.procps}/bin/pkill -SIGUSR2 -x .btop-wrapped || ${pkgs.procps}/bin/pkill -SIGUSR2 -x btop || true
        ''}";
      };
    };
  };
}
