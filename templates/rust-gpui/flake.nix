{
  description = "Rust GPUI Wayland development shell";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, rust-overlay, ... }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs {
        inherit system;
        overlays = [ rust-overlay.overlays.default ];
      };
      rustToolchain = pkgs.rust-bin.stable.latest.default.override {
        extensions = [
          "rust-src"
          "rust-analyzer"
        ];
      };
      waylandLibs = with pkgs; [
        fontconfig
        freetype
        wayland
        libxkbcommon
        vulkan-loader
      ];
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        nativeBuildInputs = with pkgs; [
          pkg-config
          rustToolchain
        ];

        buildInputs = waylandLibs;

        env = {
          # Runtime dlopen lookup (e.g. libvulkan.so.1, libwayland-client.so)
          LD_LIBRARY_PATH = pkgs.lib.makeLibraryPath waylandLibs;
          # Keep rust-analyzer pointed at this shell's stdlib instead of global rust.nix
          RUST_SRC_PATH = "${rustToolchain}/lib/rustlib/src/rust/library";
        };
      };
    };
}
