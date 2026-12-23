{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.nixos.hardware.power;

  autoPowerProfile = pkgs.writeShellScript "auto-power-profile" ''
    ac_online=0
    for supply in /sys/class/power_supply/*; do
      [ -r "$supply/type" ] && [ -r "$supply/online" ] || continue
      if [ "$(cat "$supply/type")" = "Mains" ] && [ "$(cat "$supply/online")" = "1" ]; then
        ac_online=1
        break
      fi
    done

    if [ "$ac_online" -eq 1 ]; then
      target="${cfg.autoProfile.acProfile}"
    else
      target="${cfg.autoProfile.batteryProfile}"
    fi

    ${pkgs.power-profiles-daemon}/bin/powerprofilesctl set "$target"
  '';
in
{
  options.my.nixos.hardware.power = {
    enable = lib.mkEnableOption "Intel thermal management and power profiles";

    autoProfile = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = "Automatically switch power profile on AC plug/unplug and at boot.";
      };

      acProfile = lib.mkOption {
        type = lib.types.enum [
          "performance"
          "balanced"
          "power-saver"
        ];
        default = "performance";
        description = "Power profile to activate when plugged into AC power.";
      };

      batteryProfile = lib.mkOption {
        type = lib.types.enum [
          "performance"
          "balanced"
          "power-saver"
        ];
        default = "balanced";
        description = "Power profile to activate when running on battery.";
      };
    };
  };

  config = lib.mkIf cfg.enable {
    services.thermald.enable = true;
    services.power-profiles-daemon.enable = true;

    systemd.services.auto-power-profile = lib.mkIf cfg.autoProfile.enable {
      description = "Switch power-profiles-daemon profile based on AC state";
      after = [ "power-profiles-daemon.service" ];
      wants = [ "power-profiles-daemon.service" ];
      wantedBy = [ "multi-user.target" ];

      serviceConfig = {
        Type = "oneshot";
        ExecStart = "${autoPowerProfile}";
      };
    };

    services.udev.extraRules = lib.mkIf cfg.autoProfile.enable ''
      ACTION=="change", SUBSYSTEM=="power_supply", ENV{POWER_SUPPLY_TYPE}=="Mains", TAG+="systemd", ENV{SYSTEMD_WANTS}="auto-power-profile.service"
    '';
  };
}
