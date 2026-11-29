# modules/darwin/apps.nix
#
# Reusable GUI app bundles for macOS hosts.
# Hosts opt into focused suites instead of one mixed cask list.
{
  config,
  lib,
  ...
}: let
  inherit (lib) mkEnableOption mkOption types;
  suiteCfg = config.my.darwin.suites;
  # Plain attrset. Host excludeMasApps is applied after extraMasApps merge
  # in homebrew.nix — same order as excludeCasks.
  suiteMasApps = lib.optionalAttrs suiteCfg.iWork {
    "Pages" = 361309726;
    "Keynote" = 361285480;
    "Numbers" = 361304891;
  };
in {
  options = {
    my.darwin.suites = {
      browser = mkEnableOption "web browser";
      utilities = mkEnableOption "desktop utilities (archives, screenshots, cleanup, symbols)";
      fonts = mkEnableOption "SF Pro and SF Mono";
      ai = mkEnableOption "desktop AI apps";
      network = mkEnableOption "proxy and network tools";
      development = mkEnableOption "GUI development tools (editors and containers)";
      productivity = mkEnableOption "writing and knowledge-work apps";
      communication = mkEnableOption "chat and meeting apps";
      office = mkEnableOption "Microsoft Office desktop apps";
      iWork = mkEnableOption "Apple iWork apps from the Mac App Store";
    };

    my.darwin.appBundles = {
      brews = mkOption {
        type = types.listOf types.str;
        internal = true;
        default = [];
        description = "Resolved Homebrew formulae enabled by the selected Darwin suites.";
      };

      casks = mkOption {
        type = types.listOf types.str;
        internal = true;
        default = [];
        description = "Resolved Homebrew casks enabled by the selected Darwin suites.";
      };

      masApps = mkOption {
        type = types.attrsOf types.int;
        internal = true;
        default = {};
        description = "Resolved Mac App Store apps enabled by the selected Darwin suites.";
      };
    };
  };

  config.my.darwin.appBundles = {
    brews = lib.unique (
      lib.flatten [
        (lib.optionals suiteCfg.ai [
          "ccusage"
        ])
      ]
    );

    casks = lib.unique (
      lib.flatten [
        (lib.optionals suiteCfg.browser [
          "google-chrome"
        ])
        (lib.optionals suiteCfg.utilities [
          "keka"
          "cleanshot"
          "app-cleaner"
          "sf-symbols"
          "qiuchen-appstore"
        ])
        (lib.optionals suiteCfg.fonts [
          "font-sf-pro"
          "font-sf-mono"
        ])
        (lib.optionals suiteCfg.ai [
          "chatgpt"
          "claude"
          "antigravity"
          "grok-bot"
          "codexbar"
        ])
        (lib.optionals suiteCfg.network [
          "qiuchen-netproxy"
        ])
        (lib.optionals suiteCfg.development [
          "sublime-text"
          "zed"
          "orbstack"
        ])
        (lib.optionals suiteCfg.productivity [
          "notion"
          "typora"
          "obsidian"
        ])
        (lib.optionals suiteCfg.communication [
          "qq"
          "wechat"
          "telegram"
        ])
        (lib.optionals suiteCfg.office [
          "microsoft-word"
          "microsoft-excel"
          "microsoft-powerpoint"
        ])
      ]
    );

    masApps = suiteMasApps;
  };
}
