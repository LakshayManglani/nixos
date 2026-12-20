{ lib, inputs }:

rec {
  # Recursively discover Nix modules in a directory.
  # - Imports regular *.nix files (except default.nix).
  # - If a subdirectory has default.nix, imports the directory directly and stops recursing
  #   so internal helper files (e.g., hyprland/*.lua or nixvim/*.nix) are not auto-imported.
  # - Otherwise, recurses into subdirectories.
  scanModules =
    path:
    let
      entries = builtins.readDir path;
      processEntry =
        name: type:
        let
          fullPath = path + "/${name}";
        in
        if type == "regular" then
          lib.optionals (name != "default.nix" && lib.hasSuffix ".nix" name) [ fullPath ]
        else if type == "directory" then
          if builtins.pathExists (fullPath + "/default.nix") then [ fullPath ] else scanModules fullPath
        else
          [ ];
    in
    lib.concatLists (lib.mapAttrsToList processEntry entries);

  mkSystem =
    {
      hostname,
      username ? "lakshay",
      system ? "x86_64-linux",
      hostPath,
    }:
    inputs.nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {
        inherit inputs hostname username;
        myLib = import ./. { inherit lib inputs; };
      };
      modules = [
        hostPath
        inputs.home-manager.nixosModules.home-manager
        {
          nixpkgs.overlays = import ../overlays { inherit inputs; };
          home-manager = {
            useGlobalPkgs = true;
            useUserPackages = true;
            backupFileExtension = "backup";
            extraSpecialArgs = {
              inherit inputs hostname username;
              myLib = import ./. { inherit lib inputs; };
            };
            sharedModules = [
              inputs.nixvim.homeModules.nixvim
            ];
          };
        }
      ];
    };
}
