# Channel 2: User-level Home Manager packages and program enable toggles.
# Separated into cross-platform `packages-headless` and GUI `packages-desktop`.
_: {
  flake.modules.homeManager.packages-headless = { pkgs, ... }: {
    home.packages = with pkgs; [
      ascii-image-converter
      biome
      nodejs
      nixd
      nixfmt
      rumdl
      tombi
      yamlfmt
      grok-build
    ];

    programs = {
      # Core CLI
      bat.enable = true;
      eza.enable = true;
      zoxide.enable = true;
      fastfetch.enable = true;

      # Shell & terminal editor
      fish.enable = true;
      starship.enable = true;
      yazi.enable = true;
      neovim.enable = true;

      # Dev & AI
      git.enable = true;
      lazygit.enable = true;
      gh.enable = true;
      ssh.enable = true;
      direnv.enable = true;
      devenv.enable = true;
      codex.enable = true;
      claude-code.enable = true;
      antigravity-cli.enable = true;
    };
  };

  # GUI app configurations managed by HM (macOS binaries come from packages/brew.nix).
  flake.modules.homeManager.packages-desktop = _: {
    programs = {
      ghostty.enable = true;
      zed-editor.enable = true;
    };
  };
}
