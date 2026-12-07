# Passive Ghostty terminal emulator configuration.
# Installed via Homebrew cask on macOS (`package = null`), managed via Nix on Linux.
_: {
  flake.modules.homeManager.config-ghostty =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    let
      linkDarwinBatSyntax =
        config.programs.ghostty.enable && config.programs.bat.enable && pkgs.stdenv.hostPlatform.isDarwin;
    in
    {
      programs.ghostty = {
        package = lib.mkIf pkgs.stdenv.hostPlatform.isDarwin null;
        enableFishIntegration = true;

        settings = {
          language = "en";

          # ── Font ────────────────────────────────────────────────────────────────
          font-family = [
            "Maple Mono NF CN"
            "PingFang SC"
          ];
          font-style = "default";
          font-synthetic-style = false; # disable faux bold/italic
          font-feature = "liga"; # enable ligatures
          font-size = 12;

          grapheme-width-method = "legacy";

          # Fine-tune cell metrics (0 = no adjustment).
          adjust-cell-width = 0;
          adjust-cell-height = 0;
          adjust-font-baseline = 0;

          # ── Cursor ──────────────────────────────────────────────────────────────
          cursor-style = "bar";
          cursor-style-blink = true;

          # ── Background ──────────────────────────────────────────────────────────
          background-opacity = 0.95;
          background-blur-radius = 20;

          # ── Window ──────────────────────────────────────────────────────────────
          window-decoration = true;
          window-title-font-family = ""; # inherit from font-family
          window-padding-x = 5;
          window-padding-y = 5;
          window-padding-balance = true; # keep padding symmetric across splits
          window-step-resize = false; # snap resize to cell boundaries
          window-save-state = "default";
          window-colorspace = "display-p3"; # wide-gamut colour on Apple displays
          window-padding-color = "extend"; # extend terminal background into padding

          # ── macOS ────────────────────────────────────────────────────────────────
          macos-icon = "official";
          macos-titlebar-style = "hidden"; # show tabs in the native title bar
          macos-option-as-alt = true;

          unfocused-split-opacity = 0.9;

          term = "xterm-256color";

          keybind = [
            "ctrl+alt+h=goto_split:left"
            "ctrl+alt+j=goto_split:bottom"
            "ctrl+alt+k=goto_split:top"
            "ctrl+alt+l=goto_split:right"
          ];
        };
      };

      # Link bat syntax directly from the Homebrew-installed Ghostty.app bundle
      # when package = null disables HM's built-in installBatSyntax integration.
      xdg.configFile."bat/syntaxes/ghostty.sublime-syntax" = lib.mkIf linkDarwinBatSyntax {
        source = config.lib.file.mkOutOfStoreSymlink "/Applications/Ghostty.app/Contents/Resources/bat/syntaxes/ghostty.sublime-syntax";
      };

      programs.bat.config.map-syntax = lib.mkIf linkDarwinBatSyntax [
        "${config.xdg.configHome}/ghostty/config:Ghostty Config"
      ];
    };
}
