# MacBook Pro M1 Pro — host-specific configuration.
# All shared modules are loaded by mkDarwinSystem in lib/; only values that
# differ per machine belong here.
{username, ...}: {
  imports = [
    ./hardware.nix
  ];

  my = {
    darwin = {
      suites = {
        browser = true;
        utilities = true;
        fonts = true;
        ai = true;
        network = true;
        development = true;
        productivity = true;
        communication = true; # qq + wechat
        office = false;
        iWork = false;
      };

      dock.extraPersistentApps = [
        "/System/Applications/Reminders.app"
        "/System/Applications/iPhone Mirroring.app"
        "/Users/${username}/Applications/Home Manager Apps/Ghostty.app"
        "/Applications/Google Chrome.app"
        "/Applications/ChatGPT.app"
        "/Applications/Claude.app"
        "/Applications/Antigravity.app"
        "/Applications/Sublime Text.app"
        "/Applications/Zed.app"
        "/Applications/Orbstack.app"
        "/Applications/App Cleaner 10.app"
      ];

      dock.autohide = false;

      homebrew = {
        enableRosetta = true;

        extraBrews = [
        ];

        extraCasks = [
          "betterdisplay"
          "wunderlandmedia/tap/hotkeyclash"
          "keyclu"
          "iina"
          "bambu-studio"
          "blender"
        ];

        extraMasApps = {
          "Xcode" = 497799835;
        };
      };
    };

    home.profiles = {
      base = true;
      dev = true;
    };
  };
}
