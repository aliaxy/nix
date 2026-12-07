# Passive Zed editor configuration.
# Installed via Homebrew cask on macOS (`package = null`); data files use `_`
# prefixes so import-tree ignores them.
_: {
  flake.modules.homeManager.config-zed =
    {
      lib,
      pkgs,
      ...
    }:
    {
      programs.zed-editor = {
        package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
        extensions = import ./_extensions.nix;
        userSettings = import ./_settings.nix;
      };
    };
}
