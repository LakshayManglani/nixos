{
  my.nixos = {
    core = {
      boot.enable = true;
      locale.enable = true;
      network.enable = true;
      nix.enable = true;
      security.enable = true;
      users.enable = true;
    };

    hardware = {
      audio = {
        enable = true;
        shareSink.enable = true;
      };
      bluetooth.enable = true;
      graphics.enable = true;
      keyd.enable = true;
      power.enable = true;
      storage.enable = true;
      swap.enable = true;
    };

    desktop = {
      displayManager.enable = true;
      fonts.enable = true;
      screenRecorder.enable = true;
      compositors.hyprland.enable = true;
    };
  };
}
