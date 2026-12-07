# Flake-parts core wiring: systems, third-party flakeModules, and custom flake outputs.
{
  inputs,
  lib,
  ...
}:
{
  imports = [
    inputs.flake-parts.flakeModules.modules
    inputs.treefmt-nix.flakeModule
  ];

  options.flake = {
    darwinConfigurations = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.raw;
      default = { };
      description = "Instantiated nix-darwin host configurations.";
    };

    homeConfigurations = lib.mkOption {
      type = lib.types.lazyAttrsOf lib.types.raw;
      default = { };
      description = "Instantiated standalone Home Manager configurations.";
    };
  };

  config.systems = [
    "aarch64-darwin"
    "x86_64-linux"
    "aarch64-linux"
  ];
}
