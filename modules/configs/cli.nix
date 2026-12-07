# Passive CLI tool configurations (enabled by packages/hm.nix).
_: {
  flake.modules.homeManager.config-cli =
    {
      config,
      lib,
      ...
    }:
    {
      programs.eza = {
        enableFishIntegration = true;
        colors = "always";
        icons = "always";
        extraOptions = [
          "--time-style"
          "+%Y-%m-%d %H:%M:%S"
          "--header"
          "--group-directories-first"
        ];
      };

      programs.zoxide = {
        enableFishIntegration = true;
        options = [ "--cmd cd" ];
      };

      programs.fastfetch = {
        settings = { };
      };

      home.sessionVariables = lib.mkIf config.programs.eza.enable {
        EZA_CONFIG_DIR = "$HOME/.config/eza";
      };
    };
}
