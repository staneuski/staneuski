{
  flake.overlays.default =
    final: prev:
    {
      paraview = final.callPackage ../../packages/paraview/package.nix { };
      coolprop = final.callPackage ../../packages/coolprop/package.nix { };
      refprop = final.callPackage ../../packages/refprop/package.nix { };
    }
    // prev.lib.optionalAttrs prev.stdenv.hostPlatform.isLinux {
      openfoam = final.callPackage ../../packages/openfoam/package.nix {
        version = "dev";
        rev = "20261214";
        hash = "sha256-S6yc5VET1UFmUUr13/EQ3+QWXcuMM33QNscXsfiFMpc=";
      };
      openfoam14 = final.callPackage ../../packages/openfoam/package.nix {
        version = "14";
        rev = "019a5054f840";
        hash = "sha256-gVQGOO3MFx6FErPkbBJMpWzRNJH9rvTRwPOHXMeKB0s=";
      };
    };

  perSystem =
    { pkgs, ... }:
    {
      packages = {
        inherit (pkgs) paraview coolprop refprop;
      }
      // pkgs.lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        inherit (pkgs) openfoam openfoam14;
      };
    };
}
