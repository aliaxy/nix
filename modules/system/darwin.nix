# macOS system preferences, Dock options, primary user, and login shell setup.
_: {
  flake.modules.darwin.system-darwin =
    {
      config,
      lib,
      pkgs,
      username,
      self,
      ...
    }:
    let
      inherit (lib) mkOption types;
      cfg = config.my.darwin;
    in
    {
      options.my.darwin = {
        dock = {
          position = mkOption {
            type = types.enum [
              "bottom"
              "left"
              "right"
            ];
            default = "bottom";
            description = "Edge of the screen where the Dock appears.";
          };

          tileSize = mkOption {
            type = types.int;
            default = 64;
            description = "Dock icon size in pixels.";
          };

          autohide = mkOption {
            type = types.bool;
            default = true;
            description = "Whether the Dock automatically hides when not in use.";
          };

          persistentApps = mkOption {
            type = types.listOf types.str;
            default = [
              "/System/Applications/System Settings.app"
              "/System/Applications/Messages.app"
              "/System/Applications/Mail.app"
            ];
            description = "Ordered list of application paths pinned to the Dock.";
          };
        };
      };

      config = {
        users.users.${username} = {
          home = "/Users/${username}";
          shell = pkgs.fish;
        };

        # Required by nix-darwin for multi-user setups.
        system.primaryUser = username;

        # Expose the flake revision in `darwin-version --json`.
        system.configurationRevision = self.rev or self.dirtyRev or null;

        # Set fish as the login shell via dscl, since nix-darwin does not do this
        # automatically when the shell binary lives outside /etc/shells defaults.
        system.activationScripts.setDefaultShell.text = ''
          fish=/run/current-system/sw/bin/fish
          current=$(dscl . -read /Users/${username} UserShell 2>/dev/null | awk '{print $2}')
          if [ "$current" != "$fish" ]; then
            echo "Setting default shell for ${username} to fish"
            dscl . -create /Users/${username} UserShell "$fish"
          fi
        '';

        system.defaults = {
          finder = {
            AppleShowAllExtensions = true;
            FXPreferredViewStyle = "clmv"; # Column view
          };

          dock = {
            inherit (cfg.dock) autohide;
            orientation = cfg.dock.position;
            tilesize = cfg.dock.tileSize;
            persistent-apps = cfg.dock.persistentApps;
            # Disable hot corners.
            wvous-tr-corner = 1;
            wvous-tl-corner = 1;
            wvous-bl-corner = 1;
            wvous-br-corner = 1;
          };

          NSGlobalDomain = {
            # Allow dragging windows by holding anywhere on the title bar.
            NSWindowShouldDragOnGesture = true;
            # Disable window open/close animations for snappier feel.
            NSAutomaticWindowAnimationsEnabled = false;
          };
        };
      };
    };
}
