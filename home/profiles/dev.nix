# Development profile — VCS and tooling.
# Language toolchains (go, python, rust) are managed per-project via nix-direnv.
# Network mirrors are in mirrors.nix.
{pkgs, ...}: {
  imports = [
    ./mirrors.nix
  ];

  home.packages = with pkgs; [
    nodejs
    nixd
    alejandra
    grok-build
    ccusage
  ];

  home.sessionPath = [
    "$HOME/.local/bin"
  ];

  programs.ssh = {
    enable = true;
    enableDefaultConfig = false;
    settings = {
      "github.com" = {
        hostname = "github.com";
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
    enable = true;
    settings.user.name = "aliaxy";
    settings.user.email = "aruvelut00@163.com";
    settings.init.defaultBranch = "main";
  };

  programs.lazygit = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.gh = {
    enable = true;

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
    enable = true;
    enableFishIntegration = true;
    nix-direnv.enable = true;

    config = {
      global = {
        hide_env_diff = true;
      };
    };
  };

  programs.devenv = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.codex.enable = true;
  programs.claude-code.enable = true;
  programs.antigravity-cli.enable = true;
}
