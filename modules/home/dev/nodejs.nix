{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.dev.nodejs;
  npmPrefix = "${config.xdg.dataHome}/npm";
  pnpmHome = "${config.xdg.dataHome}/pnpm";
in
{
  options.my.home.dev.nodejs = {
    enable = lib.mkEnableOption "Node.js runtime and npm toolchain";

    package = lib.mkOption {
      type = lib.types.package;
      default = pkgs.nodejs_26;
      defaultText = lib.literalExpression "pkgs.nodejs_26";
      description = "Node.js package to install (e.g. pkgs.nodejs_26, pkgs.nodejs_24).";
    };

    pnpm.enable = lib.mkOption {
      type = lib.types.bool;
      default = false;
      description = "Whether to install pnpm and configure PNPM_HOME.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      cfg.package
    ]
    ++ lib.optional cfg.pnpm.enable pkgs.pnpm;

    home.sessionVariables = {
      NPM_CONFIG_PREFIX = npmPrefix;
    }
    // lib.optionalAttrs cfg.pnpm.enable {
      PNPM_HOME = pnpmHome;
    };

    home.sessionPath = [
      "${npmPrefix}/bin"
    ]
    ++ lib.optional cfg.pnpm.enable pnpmHome;
  };
}
