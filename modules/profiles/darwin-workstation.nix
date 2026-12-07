# Shared macOS workstation preset composed from OS behavior, three-channel
# packages, passive Home Manager configs, and China network mirrors.
{ config, ... }: {
  flake.modules.darwin.workstation = { username, ... }: {
    imports = with config.flake.modules.darwin; [
      system-nix
      system-darwin
      system-homebrew
      home-bridge
      packages-nix
      packages-brew
    ];

    home-manager.users.${username}.imports = with config.flake.modules.homeManager; [
      packages-headless
      packages-desktop
      configs
      mirrors-cn
    ];
  };
}
