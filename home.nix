{ pkgs, ... }:

{
  imports = [
    ./hyprland
    ./waybar
    ./hyprlock
    ./hypridle
    ./hyprpolkitagent
    ./mako
  ];

  home.username = "lakshay";
  home.homeDirectory = "/home/lakshay";

  home.packages = with pkgs; [
    nemo
    ghostty
    bluetui
    wl-clipboard
    libnotify
    antigravity-cli
  ];

  programs.nixvim.imports = [
    ./nixvim
  ];

  programs.obsidian.enable = true;
  programs.obs-studio.enable = true;

  gtk = {
    enable = true;

    font = {
      name = "BigBlueTermPlus Nerd Font Mono";
      size = 12;
    };
  };

  qt = {
    enable = true;
    platformTheme.name = "gtk3";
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

  services.hyprpaper = {
    enable = true;
    settings = {
      preload = [
        "~/Pictures/wallpapers/Mahiru-Shiina-Light.jpg"
        "~/Pictures/wallpapers/Mahiru-Shiina-Dark.png"
      ];
      wallpaper = [
        # By display
        # {
        #   monitor = "DP-2";
        #   path = "~/wallpapers/wallpaper2.jpg";
        # }
        # By default/fallback
        {
          monitor = "";
          path = "~/Pictures/wallpapers/Mahiru-Shiina-Dark.png";
        }
      ];
    };
  };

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
}
