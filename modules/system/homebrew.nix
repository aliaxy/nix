# Homebrew engine via nix-homebrew.
# Defines `my.darwin.homebrew.*` merge/exclude options; actual packages live in
# `modules/packages/brew.nix` and host modules.
_: {
  flake.modules.darwin.system-homebrew =
    {
      config,
      lib,
      username,
      ...
    }:
    let
      inherit (lib) mkOption types;
      cfg = config.my.darwin.homebrew;

      caskType = types.coercedTo types.str (name: { inherit name; }) (
        types.submodule {
          options = {
            name = mkOption {
              type = types.str;
              description = "The name of the cask to install.";
            };
            greedy = mkOption {
              type = types.nullOr types.bool;
              default = null;
              description = "Override global greedyCasks for this cask; null inherits global setting.";
            };
          };
        }
      );

      mergedBrews = builtins.filter (b: !(builtins.elem b cfg.excludeBrews)) (lib.unique cfg.brews);

      # Deduplicate casks by name; entries specifying an explicit `greedy` flag
      # win over plain string entries regardless of module evaluation order.
      dedupCasks = builtins.foldl' (
        acc: c:
        let
          prev = acc.${c.name} or null;
          merged = if prev != null && prev.greedy != null && c.greedy == null then prev else c;
        in
        acc // { ${c.name} = merged; }
      ) { } cfg.casks;

      mergedCasks = map (c: if c.greedy == null then c.name else { inherit (c) name greedy; }) (
        builtins.filter (c: !(builtins.elem c.name cfg.excludeCasks)) (builtins.attrValues dedupCasks)
      );

      mergedMasApps = lib.filterAttrs (name: _: !(builtins.elem name cfg.excludeMasApps)) cfg.masApps;
    in
    {
      options.my.darwin.homebrew = {
        enableRosetta = mkOption {
          type = types.bool;
          default = true;
          description = "Enable Rosetta 2 support for x86_64 casks on Apple Silicon Macs.";
        };

        brews = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Homebrew formulae to install.";
        };

        excludeBrews = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Homebrew formulae to drop on this host.";
        };

        casks = mkOption {
          type = types.listOf caskType;
          default = [ ];
          description = "Homebrew casks to install (plain names or { name, greedy }).";
        };

        excludeCasks = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Homebrew casks to drop on this host.";
        };

        masApps = mkOption {
          type = types.attrsOf types.int;
          default = { };
          description = "Mac App Store apps to install (name -> Apple ID).";
        };

        excludeMasApps = mkOption {
          type = types.listOf types.str;
          default = [ ];
          description = "Mac App Store apps to drop on this host.";
        };
      };

      config = {
        nix-homebrew = {
          enable = true;
          user = username;
          autoMigrate = true;
          inherit (cfg) enableRosetta;
        };

        homebrew = {
          enable = true;
          enableFishIntegration = true;

          onActivation = {
            autoUpdate = false;
            upgrade = true;
            # Remove packages that are no longer declared.
            cleanup = "zap";

            # darwin-rebuild activation runs under `env -i` + sudo and does not
            # inherit the interactive shell. Non-secret HOMEBREW_* flags go here.
            # Secrets (e.g. HOMEBREW_GITHUB_API_TOKEN for private taps/releases)
            # must NOT be set here — they land in the world-readable nix store.
            # Put them in ~/.homebrew/brew.env instead (chmod 600); brew loads it
            # itself when activation runs `sudo --user=… --set-home brew bundle`.
            extraEnv = {
              HOMEBREW_NO_ANALYTICS = "1";
              HOMEBREW_NO_ENV_HINTS = "1";
            };
          };

          # Always upgrade casks even if they self-report as up-to-date.
          greedyCasks = true;

          taps = [
            {
              name = "aliaxy/tap";
              trusted = true;
            }
          ];

          brews = mergedBrews;
          casks = mergedCasks;
          masApps = mergedMasApps;
        };
      };
    };
}
