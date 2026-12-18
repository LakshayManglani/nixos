{ config, pkgs, ... }:

{
  imports = [
    ./hyprland
    ./waybar
    ./hyprlock
    ./hypridle
    ./hyprpolkitagent
    ./mako
    ./theme
  ];

  home.username = "lakshay";
  home.homeDirectory = "/home/lakshay";

  home.packages = with pkgs; [
    nemo-with-extensions
    file-roller
    unzip
    zip
    p7zip
    bluetui
    wl-clipboard
    libnotify
    antigravity-cli
  ];

  programs.ghostty = {
    enable = true;
    settings = {
      window-theme = "ghostty";
      gtk-toolbar-style = "flat";
      background-opacity = 0.65;
      background-blur = true;
      config-file = "?${config.xdg.cacheHome}/matugen/ghostty";
    };
  };

  programs.nixvim.imports = [
    ./nixvim
  ];

  programs.obsidian.enable = true;
  programs.obs-studio.enable = true;

  gtk = {
    enable = true;
    colorScheme = "dark";

    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };

    font = {
      name = "BigBlueTermPlus Nerd Font Mono";
      size = 12;
    };

    gtk3.extraCss = ''
      @import url("file://${config.xdg.cacheHome}/matugen/gtk.css");
    '';

    gtk4.extraCss = ''
      @import url("file://${config.xdg.cacheHome}/matugen/gtk.css");
    '';
  };

  qt = {
    enable = true;
    platformTheme.name = "qtct";
    style.name = "fusion";

    qt5ctSettings = {
      Appearance = {
        style = "Fusion";
        custom_palette = true;
        color_scheme_path = "${config.xdg.cacheHome}/matugen/qtct.conf";
        standard_dialogs = "xdgdesktopportal";
      };
    };

    qt6ctSettings = {
      Appearance = {
        style = "Fusion";
        custom_palette = true;
        color_scheme_path = "${config.xdg.cacheHome}/matugen/qtct.conf";
        standard_dialogs = "xdgdesktopportal";
      };
    };
  };

  programs.git = {
    enable = true;

    settings = {
      user = {
        name = "Lakshay Manglani";
        email = "lakshaymanglani2212@gmail.com";
      };

      init = {
        defaultBranch = "main";
      };

      push = {
        autoSetupRemote = true;
      };
    };
  };

  programs.ssh = {
    enable = true;

    enableDefaultConfig = false;

    settings = {
      "*" = {
        AddKeysToAgent = "yes";
      };

      "github.com" = {
        User = "git";
        IdentityFile = "~/.ssh/id_ecdsa";
        IdentitiesOnly = true;
      };
    };
  };

  programs.yazi.enable = true;

  home.pointerCursor = {
    enable = true;
    hyprcursor = {
      enable = true;
      size = 24;
    };
    package = pkgs.rose-pine-hyprcursor;
    name = "rose-pine-hyprcursor";
    size = 24;
  };

  services.hyprlauncher = {
    enable = true;

    settings = {
      cache = {
        enabled = true;
      };
      finders = {
        desktop_icons = true;
        math_prefix = "=";
      };
      general = {
        grab_focus = true;
      };
      ui = {
        window_size = "400 260";
      };
    };
  };

  xdg.mimeApps = {
    enable = true;

    defaultApplications = {
      "text/html" = [ "brave-browser.desktop" ];
      "x-scheme-handler/http" = [ "brave-browser.desktop" ];
      "x-scheme-handler/https" = [ "brave-browser.desktop" ];

      "inode/directory" = [ "nemo.desktop" ];
    };
  };

  home.stateVersion = "26.11";
  programs.bash = {
    enable = true;
    shellAliases = {
      btw = "echo I use NixOS, btw";
    };
  };

  xsession.preferStatusNotifierItems = true;

  services.udiskie = {
    enable = true;
    automount = true;
    notify = true;
    tray = "auto";
  };

  systemd.user.paths = {
    ghostty-theme = {
      Unit = {
        Description = "Watch Matugen Ghostty theme changes";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Path = {
        PathChanged = "${config.xdg.cacheHome}/matugen/ghostty";
        Unit = "ghostty-theme.service";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };

    hyprlauncher-theme = {
      Unit = {
        Description = "Watch Matugen hyprtoolkit config changes";
        After = [ "graphical-session.target" ];
        PartOf = [ "graphical-session.target" ];
      };
      Path = {
        PathChanged = "${config.xdg.configHome}/hypr/hyprtoolkit.conf";
        Unit = "hyprlauncher-theme.service";
      };
      Install = {
        WantedBy = [ "graphical-session.target" ];
      };
    };
  };

  systemd.user.services = {
    ghostty-theme = {
      Unit = {
        Description = "Reload Ghostty on theme change";
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.writeShellScript "reload-ghostty-theme" ''
          ${pkgs.procps}/bin/pkill -SIGUSR2 -x .ghostty-wrappe || ${pkgs.procps}/bin/pkill -SIGUSR2 -x ghostty || true
        ''}";
      };
    };

    hyprlauncher-theme = {
      Unit = {
        Description = "Restart hyprlauncher on theme change";
        ConditionEnvironment = "WAYLAND_DISPLAY";
      };
      Service = {
        Type = "oneshot";
        ExecStart = "${pkgs.systemd}/bin/systemctl --user try-restart hyprlauncher.service";
      };
    };
  };
}
