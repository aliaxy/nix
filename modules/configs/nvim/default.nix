# Passive Neovim configuration.
# Symlinks Lua config tree from `_config/` (ignored by import-tree); plugins
# are managed at runtime by lazy.nvim.
_: {
  flake.modules.homeManager.config-nvim =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      programs.neovim = {
        defaultEditor = true;
        withPython3 = true;
        withRuby = false;

        viAlias = true;
        vimAlias = true;

        # System-level runtime dependencies (LSP servers, search backends, etc.)
        extraPackages = with pkgs; [
          ripgrep # required by telescope.nvim / fzf-lua for live grep
          fd # fast file finder used by telescope.nvim
          doq
          tree-sitter
          lua51Packages.luarocks
        ];

        initLua = ''
          require("core")
        '';
      };

      xdg.configFile."nvim" = lib.mkIf config.programs.neovim.enable {
        source = ./_config;
        recursive = true;
      };
    };
}
