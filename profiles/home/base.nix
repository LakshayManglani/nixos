{
  my.home = {
    core = {
      identity.enable = true;
      mime.enable = true;
    };

    shell = {
      bash.enable = true;
      cliTools.enable = true;
      git.enable = true;
      ssh.enable = true;
      yazi.enable = true;
      nixvim.enable = true;
      direnv.enable = true;
      fastfetch.enable = true;
      btop.enable = true;
      tmux = {
        enable = true;
        modeKey = "M-Space";
      };
    };
  };
}
