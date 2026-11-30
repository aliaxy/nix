# Generic host and Home Manager constructors exported under `flake.lib`.
{
  inputs,
  lib,
  self,
  ...
}: {
  flake.lib = {
    # Build a macOS (nix-darwin) host configuration.
    mkDarwinHost = {
      hostname,
      username,
      system ? "aarch64-darwin",
      stateVersion ? 6,
      modules ? [],
    }:
      inputs.nix-darwin.lib.darwinSystem {
        inherit system;
        specialArgs = {
          inherit
            inputs
            self
            hostname
            username
            ;
        };
        modules =
          [
            inputs.nix-homebrew.darwinModules.nix-homebrew
            inputs.home-manager.darwinModules.home-manager
            {
              nixpkgs.hostPlatform = lib.mkDefault system;
              system.stateVersion = lib.mkDefault stateVersion;
            }
          ]
          ++ modules;
      };

    # Build a standalone Home Manager configuration (for Ubuntu/Debian WSL, VPS, etc.).
    # Note: for future NixOS / NixOS-WSL hosts, add a `mkNixosHost` helper here
    # using `inputs.nixpkgs.lib.nixosSystem` and `inputs.home-manager.nixosModules.home-manager`.
    mkHomeConfig = {
      username,
      hostname ? "linux",
      system ? "x86_64-linux",
      modules ? [],
    }:
      inputs.home-manager.lib.homeManagerConfiguration {
        pkgs = import inputs.nixpkgs {
          inherit system;
          config.allowUnfree = true;
        };
        extraSpecialArgs = {
          inherit
            inputs
            username
            hostname
            ;
        };
        modules =
          [
            ({pkgs, ...}: {
              home.username = lib.mkDefault username;
              home.homeDirectory = lib.mkDefault (
                if pkgs.stdenv.hostPlatform.isDarwin
                then "/Users/${username}"
                else "/home/${username}"
              );
            })
          ]
          ++ modules;
      };
  };
}
