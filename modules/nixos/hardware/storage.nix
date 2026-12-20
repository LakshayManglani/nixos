{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.nixos.hardware.storage;
in
{
  options.my.nixos.hardware.storage = {
    enable = lib.mkEnableOption "removable media mounting, GVFS, thumbnails, and filesystem tools";
  };

  config = lib.mkIf cfg.enable {
    services.udisks2.enable = true;
    services.gvfs.enable = true;
    services.tumbler.enable = true;

    environment.systemPackages = with pkgs; [
      exfatprogs
      ntfs3g
    ];
  };
}
