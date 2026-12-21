{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.shell.tmux;
  tmuxConf = "${config.xdg.configHome}/tmux/tmux.conf";
  wlCopy = "${pkgs.wl-clipboard}/bin/wl-copy";
  stay = "switch-client -T TMUX_MODE";
  usePrefix = cfg.prefix != null && cfg.prefix != "None";

  mkSelectWindowBind =
    n:
    let
      idx = toString n;
    in
    ''bind-key -T TMUX_MODE ${idx} if-shell -F '#{m:* ${idx} *, #{W:#{window_index} }}' 'select-window -t ${idx}' "" \; ${stay}'';

  selectWindowBinds = lib.concatMapStringsSep "\n" mkSelectWindowBind (lib.range 1 9);
in
{
  options.my.home.shell.tmux = {
    enable = lib.mkEnableOption "tmux terminal multiplexer with sticky modal TMUX_MODE";

    modeKey = lib.mkOption {
      type = lib.types.str;
      default = "M-Space";
      description = "Key binding used to enter and exit sticky TMUX_MODE.";
    };

    prefix = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "Optional traditional tmux prefix key (null disables prefix so Ctrl+b stays free and modeKey is never shadowed).";
    };
  };

  config = lib.mkIf cfg.enable {
    assertions = [
      {
        assertion = !usePrefix || cfg.modeKey != cfg.prefix;
        message = "my.home.shell.tmux.modeKey (${cfg.modeKey}) must differ from prefix (${toString cfg.prefix}) because tmux checks prefix before the root key table.";
      }
    ];

    programs.tmux = {
      enable = true;
      terminal = "tmux-256color";
      mouse = true;
      keyMode = "vi";
      baseIndex = 1;
      escapeTime = 0;
      focusEvents = true;
      historyLimit = 10000;
      customPaneNavigationAndResize = true;
      resizeAmount = 5;
    }
    // lib.optionalAttrs usePrefix {
      prefix = cfg.prefix;
    }
    // {
      extraConfig = ''
        ${lib.optionalString (!usePrefix) ''
          # Disable traditional prefix so Ctrl+b stays free (e.g. Neovim page-up)
          # and modeKey is never shadowed by the prefix key table.
          unbind-key C-b
          set-option -g prefix None
        ''}

        # Truecolor support (Ghostty)
        set -as terminal-features ",*:RGB"

        # Clean window numbering and keep client attached when destroying a session
        set -g renumber-windows on
        set -g detach-on-destroy off

        # Wayland clipboard integration (self-contained store path)
        set -s set-clipboard on
        set -s copy-command "${wlCopy}"
        bind-key -T copy-mode-vi v send-keys -X begin-selection
        bind-key -T copy-mode-vi y send-keys -X copy-pipe-and-cancel "${wlCopy}"

        ${lib.optionalString usePrefix ''
          # Direct prefix conveniences (when optional prefix is enabled)
          bind | split-window -h -c "#{pane_current_path}"
          bind - split-window -v -c "#{pane_current_path}"
          bind c new-window -c "#{pane_current_path}"
          bind r source-file "${tmuxConf}" \; display-message "tmux config reloaded"
        ''}

        # --------------------------------------------
        # Sticky Modal TMUX_MODE (mirroring Hyprland)
        # Press modeKey (Alt+Space) to enter; Esc/CapsLock/Alt+Space/q to exit
        # --------------------------------------------
        bind-key -n ${cfg.modeKey} ${stay}
        bind-key -T TMUX_MODE Escape switch-client -T root
        bind-key -T TMUX_MODE ${cfg.modeKey} switch-client -T root
        bind-key -T TMUX_MODE q switch-client -T root

        # Pane navigation (stays in TMUX_MODE)
        bind-key -T TMUX_MODE h if-shell -F '#{>:#{window_panes},1}' 'select-pane -L' "" \; ${stay}
        bind-key -T TMUX_MODE j if-shell -F '#{>:#{window_panes},1}' 'select-pane -D' "" \; ${stay}
        bind-key -T TMUX_MODE k if-shell -F '#{>:#{window_panes},1}' 'select-pane -U' "" \; ${stay}
        bind-key -T TMUX_MODE l if-shell -F '#{>:#{window_panes},1}' 'select-pane -R' "" \; ${stay}
        bind-key -T TMUX_MODE o if-shell -F '#{>:#{window_panes},1}' 'select-pane -t :.+' "" \; ${stay}

        # Pane resizing (stays in TMUX_MODE)
        bind-key -T TMUX_MODE H resize-pane -L 5 \; ${stay}
        bind-key -T TMUX_MODE J resize-pane -D 5 \; ${stay}
        bind-key -T TMUX_MODE K resize-pane -U 5 \; ${stay}
        bind-key -T TMUX_MODE L resize-pane -R 5 \; ${stay}

        # Splits, zoom, close pane (stays in TMUX_MODE)
        bind-key -T TMUX_MODE | split-window -h -c "#{pane_current_path}" \; ${stay}
        bind-key -T TMUX_MODE v split-window -h -c "#{pane_current_path}" \; ${stay}
        bind-key -T TMUX_MODE - split-window -v -c "#{pane_current_path}" \; ${stay}
        bind-key -T TMUX_MODE s split-window -v -c "#{pane_current_path}" \; ${stay}
        bind-key -T TMUX_MODE z if-shell -F '#{>:#{window_panes},1}' 'resize-pane -Z' "" \; ${stay}
        bind-key -T TMUX_MODE x kill-pane \; ${stay}

        # Windows (stays in TMUX_MODE for navigation/creation; missing indices and single-window n/p stay in mode)
        bind-key -T TMUX_MODE c new-window -c "#{pane_current_path}" \; ${stay}
        bind-key -T TMUX_MODE n if-shell -F '#{>:#{session_windows},1}' 'next-window' "" \; ${stay}
        bind-key -T TMUX_MODE . if-shell -F '#{>:#{session_windows},1}' 'next-window' "" \; ${stay}
        bind-key -T TMUX_MODE p if-shell -F '#{>:#{session_windows},1}' 'previous-window' "" \; ${stay}
        bind-key -T TMUX_MODE , if-shell -F '#{>:#{session_windows},1}' 'previous-window' "" \; ${stay}
        ${selectWindowBinds}

        # Interactive window/session pickers & prompts (auto-exit to typing)
        bind-key -T TMUX_MODE w choose-tree -Zw
        bind-key -T TMUX_MODE R command-prompt -I "#W" "rename-window '%%'"
        bind-key -T TMUX_MODE '&' confirm-before -p "kill-window #W? (y/n)" kill-window
        bind-key -T TMUX_MODE d detach-client
        bind-key -T TMUX_MODE C command-prompt -p "new session:" "new-session -d -c '#{pane_current_path}' -s '%%' ; switch-client -t '%%'"
        bind-key -T TMUX_MODE S choose-tree -Zs
        bind-key -T TMUX_MODE '$' command-prompt -I "#S" "rename-session '%%'"
        bind-key -T TMUX_MODE : command-prompt

        # Copy mode, paste, and reload
        bind-key -T TMUX_MODE [ copy-mode
        bind-key -T TMUX_MODE ] paste-buffer
        bind-key -T TMUX_MODE r source-file "${tmuxConf}" \; display-message "tmux config reloaded" \; ${stay}

        # Swallow unmapped keys so typos do not leak into terminal/Neovim
        bind-key -T TMUX_MODE Any ${stay}

        # Minimal status bar (bg=default keeps Ghostty translucency; shows -- TMUX -- badge in modal mode)
        set -g status-style "bg=default,fg=white"
        set -g status-left-length 45
        set -g status-right-length 40
        set -g status-left "#{?#{==:#{client_key_table},TMUX_MODE},#[fg=black,bg=yellow,bold] -- TMUX -- #[default] ,}#[fg=blue,bold] #S #[default]"
        set -g status-right "#[fg=brightblack]%H:%M "
        setw -g window-status-format " #I:#W "
        setw -g window-status-current-format "#[fg=black,bg=blue,bold] #I:#W #[default]"
        set -g pane-border-style "fg=brightblack"
        set -g pane-active-border-style "fg=blue"
      '';
    };
  };
}
