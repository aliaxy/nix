# MacBook Air M4 — host-specific overrides on top of `darwin.workstation`.
{ config, ... }: {
  flake.darwinConfigurations.mba-m4 = config.flake.lib.mkDarwinHost {
    hostname = "mba-m4";
    username = "aliaxy";
    modules = [
      config.flake.modules.darwin.workstation
      ({ username, ... }: {
        home-manager.users.${username}.programs.aerospace.enable = true;

        my.darwin.homebrew = {
          brews = [
            "xcode-build-server"
          ];

          casks = [
            "feishu"
            "tencent-meeting"
            "wechatwork"
            "sonatelle/tap/rondo"
            {
              name = "microsoft-word";
              greedy = false;
            }
            {
              name = "microsoft-excel";
              greedy = false;
            }
            {
              name = "microsoft-powerpoint";
              greedy = false;
            }
          ];

          masApps = {
            "Pages" = 361309726;
            "Keynote" = 361285480;
            "Numbers" = 361304891;
          };
        };

        my.darwin.dock.persistentApps = [
          "/System/Applications/System Settings.app"
          "/System/Applications/Messages.app"
          "/System/Applications/Mail.app"
          "/System/Applications/Reminders.app"
          "/System/Applications/iPhone Mirroring.app"
          "/Applications/Ghostty.app"
          "/Applications/Google Chrome.app"
          "/Applications/Notion.app"
          "/Applications/Sublime Text.app"
          "/Applications/Zed.app"
          "/Applications/Orbstack.app"
          "/Applications/App Cleaner 10.app"
        ];
      })
    ];
  };
}
