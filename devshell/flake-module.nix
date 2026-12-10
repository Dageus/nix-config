{
  perSystem =
    { config, pkgs, ... }:
    {
      formatter = pkgs.nixfmt;

      devShells.default = pkgs.callPackage ./. {
        inherit (config) formatter;
      };

      devShells.rust = pkgs.callPackage ./rust.nix { };
      devShells.python = pkgs.callPackage ./python.nix { };
      devShells.go = pkgs.callPackage ./go.nix { };
    };
}
