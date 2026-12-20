{
  hostname,
  username,
  ...
}:

{
  imports = [
    ../common
    ./hardware-configuration.nix
    ../../modules/nixos
    ../../profiles/nixos/workstation.nix
  ];

  networking.hostName = hostname;

  home-manager.users.${username} = {
    imports = [
      ../../modules/home
      ../../profiles/home/base.nix
      ../../profiles/home/dev.nix
      ../../profiles/home/desktop-hyprland.nix
      ../../profiles/home/apps-daily.nix
    ];
  };

  # Do not change unless migrating state carefully.
  system.stateVersion = "26.11";
}
