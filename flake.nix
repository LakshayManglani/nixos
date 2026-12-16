{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    nixvim.url = "github:nix-community/nixvim/nixos-26.11";

    hyprcapture.url = "github:gfhdhytghd/HyprCapture";
  };
  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nixvim,
      hyprcapture,
      ...
    }:
    {
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        modules = [
          ./configuration.nix
          home-manager.nixosModules.home-manager
          {
            nixpkgs.overlays = [
              hyprcapture.overlays.default
            ];
          }
          {
            home-manager = {
              useGlobalPkgs = true;
              useUserPackages = true;
              users.lakshay = import ./home.nix;
              backupFileExtension = "backup";
              sharedModules = [
                nixvim.homeModules.nixvim
              ];
            };
          }
        ];
      };
    };
}
