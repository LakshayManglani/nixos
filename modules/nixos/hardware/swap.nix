{ config, lib, ... }:

let
  cfg = config.my.nixos.hardware.swap;
in
{
  options.my.nixos.hardware.swap = {
    enable = lib.mkEnableOption "hybrid swap (zramSwap + declarative SSD swap file)";

    zram = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable compressed in-RAM zram swap (first line of defense).";
      };

      memoryPercent = lib.mkOption {
        type = lib.types.int;
        default = 50;
        description = "Percentage of RAM allocated as maximum zram swap size.";
      };

      algorithm = lib.mkOption {
        type = lib.types.str;
        default = "zstd";
        description = "Compression algorithm used by zram.";
      };
    };

    swapFile = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Enable declarative SSD swap file (overflow safety net).";
      };

      path = lib.mkOption {
        type = lib.types.str;
        default = "/var/lib/swapfile";
        description = "Filesystem path for the swap file.";
      };

      sizeMiB = lib.mkOption {
        type = lib.types.int;
        default = 16 * 1024;
        description = "Swap file size in MiB (resizable declaratively).";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    zramSwap = lib.mkIf cfg.zram.enable {
      enable = true;
      algorithm = cfg.zram.algorithm;
      memoryPercent = cfg.zram.memoryPercent;
      # Always prefer fast compressed RAM over SSD overflow
      priority = 100;
    };

    boot.kernel.sysctl = lib.mkIf cfg.zram.enable {
      # Read 1 page at a time from zram instead of 8-page readahead
      "vm.page-cluster" = 0;
    };

    swapDevices = lib.mkIf cfg.swapFile.enable [
      {
        device = cfg.swapFile.path;
        size = cfg.swapFile.sizeMiB;
        priority = 10;
      }
    ];
  };
}
