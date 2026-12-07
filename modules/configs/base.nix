# Home Manager base configuration (stateVersion, Catppuccin) and Darwin HM bridge.
{
  config,
  inputs,
  ...
}:
{
  flake.modules.darwin.home-bridge =
    {
      username,
      hostname,
      ...
    }:
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = {
          inherit
            inputs
            username
            hostname
            ;
        };
      };
    };

  flake.modules.homeManager.config-base = _: {
    imports = [
      inputs.catppuccin.homeModules.catppuccin
    ];

    # DO NOT change this value after the initial install, even when upgrading Home Manager.
    home.stateVersion = "25.11";

    # Suppress the default MOTD on login.
    home.file.".hushlogin".text = "";

    catppuccin = {
      enable = true;
      autoEnable = true;
      flavor = "macchiato";
      accent = "lavender";
      # Neovim uses lazy.nvim to vendor catppuccin/nvim directly.
      nvim.enable = false;
    };
  };

  # Aggregate all passive Home Manager configs so profiles import a single module.
  flake.modules.homeManager.configs = {
    imports = with config.flake.modules.homeManager; [
      config-base
      config-agents
      config-cli
      config-dev
      config-fish
      config-starship
      config-yazi
      config-ghostty
      config-aerospace
      config-nvim
      config-zed
    ];
  };
}
