{
  description = "Nix packages for velocityzen's apps";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs =
    { self, nixpkgs }:
    let
      inherit (nixpkgs) lib;

      # The macOS builds of the apps are for Apple silicon alone.
      systems = [
        "aarch64-darwin"
        "aarch64-linux"
        "x86_64-linux"
      ];

      # Each folder in pkgs is a package of the folder's name, which its
      # package.nix builds.
      names = lib.attrNames (lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./pkgs));
      packagesFor =
        pkgs: lib.genAttrs names (name: pkgs.callPackage (./pkgs + "/${name}/package.nix") { });
    in
    {
      # Each package, for the nixpkgs of any system.
      overlays.default = final: prev: packagesFor final;

      # The packages for each system that they build on: the apps on macOS
      # alone, Runners, App Stores and Files on macOS and Linux.
      packages = lib.genAttrs systems (
        system:
        let
          pkgs = nixpkgs.legacyPackages.${system};
        in
        lib.filterAttrs (_: lib.meta.availableOn pkgs.stdenv.hostPlatform) (packagesFor pkgs)
      );

      formatter = lib.genAttrs systems (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
    };
}
