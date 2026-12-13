{ config, pkgs, ... }:

{
  home.username = "lakshay";
  home.homeDirectory = "/home/lakshay";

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
        "~/Pictures/wallpapers/Mahiru-Shiina-Background-Pictures-scaled.jpg"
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
          path = "~/Pictures/wallpapers/Mahiru-Shiina-Background-Pictures-scaled.jpg";
        }
      ];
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
