{
  description = "Modular NixOS & Home Manager desktop configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim.url = "github:nix-community/nixvim/nixos-26.11";

    hyprcapture.url = "github:gfhdhytghd/HyprCapture";

    wallr.url = "github:programmersd21/wallr";
  };

  outputs =
    { nixpkgs, ... }@inputs:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      myLib = import ./lib {
        inherit (nixpkgs) lib;
        inherit inputs;
      };
    in
    {
      nixosConfigurations.nixos = myLib.mkSystem {
        hostname = "nixos";
        username = "lakshay";
        inherit system;
        hostPath = ./hosts/nixos;
      };

      formatter.${system} = pkgs.nixfmt-tree;

      templates = {
        rust-gpui = {
          path = ./templates/rust-gpui;
          description = "Rust GPUI Wayland devShell (uses global rust toolchain)";
        };
      };
    };
}
