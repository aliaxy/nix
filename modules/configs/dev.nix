# Passive developer tooling configurations (VCS, SSH, direnv, devenv).
_: {
  flake.modules.homeManager.config-dev = _: {
    home.sessionPath = [
      "$HOME/.local/bin"
    ];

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
        hosts = ["https://github.com"];
      };
    };

    programs.direnv = {
      enableFishIntegration = true;
      nix-direnv.enable = true;

      config = {
        global = {
          hide_env_diff = true;
        };
      };
    };

    programs.devenv = {
      enableFishIntegration = true;
    };
  };
}
