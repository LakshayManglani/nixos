{ config, lib, ... }:

let
  cfg = config.my.home.apps.editors.vscode;
in
{
  options.my.home.apps.editors.vscode = {
    enable = lib.mkEnableOption "VsCode Editor";
  };

  config = lib.mkIf cfg.enable {
    programs.vscode.enable = true;
  };
}
