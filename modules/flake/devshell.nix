# Unified formatting/linting via treefmt-nix and developer shell.
_: {
  perSystem = {pkgs, ...}: {
    treefmt = {
      projectRootFile = "flake.nix";
      programs = {
        alejandra.enable = true;
        deadnix.enable = true;
        statix.enable = true;
      };
    };

    devShells.default = pkgs.mkShellNoCC {
      packages = with pkgs; [
        alejandra
        deadnix
        statix
        nixd
      ];
    };
  };
}
