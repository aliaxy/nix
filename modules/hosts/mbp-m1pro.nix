# MacBook Pro M1 Pro — host-specific overrides on top of `darwin.workstation`.
{config, ...}: {
  flake.darwinConfigurations.mbp-m1pro = config.flake.lib.mkDarwinHost {
    hostname = "mbp-m1pro";
    username = "aliaxy";
    modules = [
      config.flake.modules.darwin.workstation
      ({pkgs, ...}: {
        # Headless Mac driving a 1K display — use hinted Maple Mono for crisp low-DPI rendering.
        my.darwin.fonts.mapleMono = pkgs.maple-mono.NF-CN;

        my.darwin.dock = {
          autohide = false;
          persistentApps = [
            "/System/Applications/System Settings.app"
            "/System/Applications/Messages.app"
            "/System/Applications/Mail.app"
            "/System/Applications/Reminders.app"
            "/System/Applications/iPhone Mirroring.app"
            "/Applications/Ghostty.app"
            "/Applications/Google Chrome.app"
            "/Applications/ChatGPT.app"
            "/Applications/Claude.app"
            "/Applications/Antigravity.app"
            "/Applications/Sublime Text.app"
            "/Applications/Zed.app"
            "/Applications/Orbstack.app"
            "/Applications/App Cleaner 10.app"
          ];
        };

        my.darwin.homebrew.casks = [
          "betterdisplay"
          "wunderlandmedia/tap/hotkeyclash"
          "keyclu"
          "iina"
          "blender"
        ];
      })
    ];
  };
}
