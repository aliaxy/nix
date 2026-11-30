# Channel 3: Shared macOS Homebrew formulae, casks, and Mac App Store apps.
# Host-specific additions/exclusions belong in `modules/hosts/<hostname>.nix`.
_: {
  flake.modules.darwin.packages-brew = _: {
    my.darwin.homebrew = {
      brews = [
        "ccusage"
      ];

      casks = [
        # Terminal & editors (configured by HM with package = null)
        "ghostty"
        "zed"
        "sublime-text"

        # Fonts
        "font-sf-pro"
        "font-sf-mono"

        # Browser & network
        "google-chrome"
        "qiuchen-netproxy"

        # AI desktop apps
        "chatgpt"
        "claude"
        "antigravity"
        "grok-bot"
        "codexbar"

        # Utilities & containers
        "keka"
        "cleanshot"
        "app-cleaner"
        "sf-symbols"
        "qiuchen-appstore"
        "orbstack"

        # Productivity & notes
        "notion"
        "typora"
        "obsidian"

        # Communication
        "qq"
        "wechat"
        "telegram"

        # 3D printing
        "bambu-studio"
      ];

      masApps = {
        "Xcode" = 497799835;
      };
    };
  };
}
