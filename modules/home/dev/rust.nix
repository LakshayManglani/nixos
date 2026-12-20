{
  config,
  lib,
  pkgs,
  ...
}:

let
  cfg = config.my.home.dev.rust;
in
{
  options.my.home.dev.rust = {
    enable = lib.mkEnableOption "Rust toolchain (nixpkgs cargo, rustc, rustfmt, clippy, rust-analyzer)";
  };

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      cargo
      rustc
      rustfmt
      clippy
      rust-analyzer
      gcc
    ];

    home.sessionVariables = {
      RUST_SRC_PATH = "${pkgs.rust.packages.stable.rustPlatform.rustLibSrc}";
    };

    home.sessionPath = [
      "$HOME/.cargo/bin"
    ];
  };
}
