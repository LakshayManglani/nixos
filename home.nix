{ config, pkgs, ... }:

{
  imports = [
    ./hyprland/hyprland.nix
  ];

  home.username = "lakshay";
  home.homeDirectory = "/home/lakshay";

  home.packages = with pkgs; [
    nemo
    ghostty
    bluetui
  ];

  programs.nixvim = {
    enable = true;
    defaultEditor = true;

    viAlias = true;
    vimAlias = true;

    extraPackages = with pkgs; [
      nixfmt
      stylua
    ];

    dependencies.ripgrep.enable = true;
    dependencies.fd.enable = true;

    plugins.treesitter = {
      enable = true;
      highlight.enable = true;
      indent.enable = true;

      grammarPackages = with config.programs.nixvim.plugins.treesitter.package.builtGrammars; [
        json
        lua
        markdown
        nix
      ];
    };

    plugins.lsp.enable = true;

    lsp.servers = {
      nil_ls.enable = true;
      lua_ls.enable = true;
    };

    plugins.conform-nvim = {
      enable = true;

      settings = {
        formatters_by_ft = {
          nix = [ "nixfmt" ];
          lua = [ "stylua" ];
        };

        format_on_save = {
          timeout_ms = 500;
          lsp_format = "fallback";
        };
      };
    };

    plugins.blink-cmp = {
      enable = true;
    };

    plugins.telescope = {
      enable = true;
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

  home.stateVersion = "26.11";
  programs.bash = {
    enable = true;
    shellAliases = {
      btw = "echo I use NixOS, btw";
    };
  };
}
