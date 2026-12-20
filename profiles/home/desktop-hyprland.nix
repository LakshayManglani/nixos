{
  my.home = {
    desktop = {
      defaults = {
        compositor = "hyprland";
        terminal = "ghostty";
        browser = "brave";
        browserDesktop = "brave-browser.desktop";
        fileManager = "nemo";
        fileManagerDesktop = "nemo.desktop";
        launcher = "hyprlauncher";
        locker = "hyprlock";
        dpmsOffCmd = "hyprctl dispatch dpms off";
        dpmsOnCmd = "hyprctl dispatch dpms on";
      };

      compositors.hyprland.enable = true;

      shell = {
        hypridle.enable = true;
        hyprlauncher.enable = true;
        hyprlock.enable = true;
        hyprpolkitagent.enable = true;
        mako.enable = true;
        rofi.enable = true;
        udiskie.enable = true;
        waybar.enable = true;
      };
    };

    theme = {
      matugen.enable = true;
      cursor.enable = true;
      gtk.enable = true;
      qt.enable = true;
      wallr.enable = true;
    };
  };
}
