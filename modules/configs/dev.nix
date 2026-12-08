# Passive developer tooling configurations (VCS, SSH, direnv, devenv).
_: {
  flake.modules.homeManager.config-dev =
    {
      config,
      lib,
      ...
    }:
    {
      home.sessionPath = [
        "$HOME/.local/bin"
      ];

      # Global fallback style configs when a project does not provide its own
      # `.yamlfmt`, `tombi.toml`, or `.rumdl.toml` (all three natively fall back to XDG config).
      xdg.configFile = {
        "yamlfmt/.yamlfmt".text = ''
          formatter:
            type: basic
            indent: 2
            retain_line_breaks_single: true
            pad_line_comments: 1
            include_document_start: false
        '';

        "tombi/config.toml".text = ''
          [format.rules]
          indent-style = "space"
          indent-width = 2
          line-width = 100
          string-quote-style = "double"
          inline-table-brace-space-width = 1
          array-bracket-space-width = 0
          indent-sub-tables = false
          indent-table-key-value-pairs = false
          key-value-equals-sign-alignment = false
        '';

        "rumdl/rumdl.toml".text = ''
          [global]
          line-length = 120
          disable = ["MD033", "MD041"]
          extend-enable = ["MD060", "MD089"]

          [MD060]
          style = "aligned"
        '';

        # Keep top-level keys before optional `[[index]]` appended by mirrors-cn.nix.
        "uv/uv.toml".text = lib.mkBefore ''
          python-downloads = "never"
          python-preference = "only-system"
        '';
      };

      programs.ssh = {
        enableDefaultConfig = false;
        settings = {
          "github.com" = {
            hostname = "ssh.github.com";
            port = "443";
            user = "git";
            identityFile = "~/.ssh/id_ed25519_github";
          };
          "ax3000t" = {
            hostname = "192.168.1.1";
            user = "root";
            identityFile = "~/.ssh/id_ed25519_ax3000t";
          };
          "vps" = {
            hostname = "35.212.171.163";
            user = "aliaxyleo";
            identityFile = "~/.ssh/id_rsa_gcp";
          };
        };
      };

      programs.git = {
        settings.user.name = "aliaxy";
        settings.user.email = "aruvelut00@163.com";
        settings.init.defaultBranch = "main";
      };

      programs.lazygit = {
        enableFishIntegration = true;
      };

      programs.gh = {
        settings = {
          git_protocol = "ssh";
          editor = "nvim";

          aliases = {
            co = "pr checkout";
            pv = "pr view";
            pl = "pr list";
            il = "issue list";
            rv = "repo view";
          };
        };

        gitCredentialHelper = {
          enable = true;
          hosts = [ "https://github.com" ];
        };
      };

      programs.direnv = {
        enableFishIntegration = true;
        nix-direnv.enable = true;

        # Lazily load devenv's direnvrc so its internal helpers (_nix_import_env,
        # _nix_direnv_preflight) never clobber nix-direnv in `use flake` projects.
        stdlib = lib.mkIf config.programs.devenv.enable ''
          use_devenv() {
            export DEVENV_BIN="''${DEVENV_BIN:-${lib.getExe config.programs.devenv.package}}"
            eval "$("$DEVENV_BIN" direnvrc)"
            use_devenv "$@"
          }
        '';

        config = {
          global = {
            hide_env_diff = true;
          };
        };
      };

      # Route auto-activation exclusively through direnv so Ghostty and Zed share
      # one environment mechanism (HM shell integrations default to true).
      programs.devenv = {
        enableBashIntegration = false;
        enableFishIntegration = false;
        enableNushellIntegration = false;
        enableZshIntegration = false;
      };
    };
}
