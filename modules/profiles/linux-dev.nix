# Cross-platform headless developer profile (used by eval-linux-home and
# future standalone Linux / WSL / VPS Home Manager setups).
{ config, ... }: {
  flake.modules.homeManager.linux-dev = {
    imports = [
      config.flake.modules.homeManager.packages-headless
      config.flake.modules.homeManager.configs
    ];
  };
}
