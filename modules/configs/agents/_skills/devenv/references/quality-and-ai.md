# Code Quality, Generated Files, AI & Devcontainer

## `devenv/quality.nix` (Files, Treefmt, Git Hooks, Claude Code, Devcontainer)

```nix
{ pkgs, lib, config, ... }:
let
  biomeSettings = {
    formatter = {
      indentStyle = "space";
      indentWidth = 2;
      lineWidth = 100;
    };
    javascript.formatter = {
      quoteStyle = "double";
      semicolons = "always";
      trailingCommas = "all";
    };
  };
in
{
  files = {
    ".golangci.yml" = {
      copyMode = "copy";
      yaml = {
        version = "2"; # required for golangci-lint v2
        linters.default = "standard";
      };
    };

    "biome.json" = {
      copyMode = "copy";
      json = biomeSettings;
    };
  };

  treefmt = {
    enable = true;
    config = {
      programs = {
        gofumpt.enable = true;
        nixfmt.enable = true;
        biome = {
          enable = true;
          formatCommand = "format";
          settings = biomeSettings;
        };
        yamlfmt = {
          enable = true;
          settings.formatter = {
            type = "basic";
            indent = 2;
            retain_line_breaks_single = true;
            pad_line_comments = 1;
            include_document_start = false;
          };
        };
        tombi.enable = true;
        rumdl-format.enable = true;
      };
      settings.global.excludes = [
        ".devenv/**"
        ".direnv/**"
        ".claude/**"
        ".devcontainer/**"
        ".golangci.yml"
        ".pre-commit-config.yaml"
        "biome.json"
        ".env*"
        "*.lock"
        "*.sql"
        "bin/**"
      ];
    };
  };

  # Expose enabled treefmt formatters onto PATH for editors (via direnv)
  packages = lib.optionals (!config.container.isBuilding) (
    lib.attrValues config.treefmt.config.build.programs
  );

  git-hooks.hooks = {
    treefmt.enable = true;
    golangci-lint = {
      enable = true;
      package = pkgs.golangci-lint;
    };
    shellcheck = {
      enable = true;
      excludes = [ "^\\.envrc$" ];
    };
    go-vet = {
      enable = true;
      name = "go-vet";
      entry = "${lib.getExe' config.languages.go.package "go"} vet ./...";
      files = "\\.go$";
      pass_filenames = false;
    };
  };

  difftastic.enable = true;

  # git-hooks-run PostToolUse hook is enabled automatically when git-hooks is active
  claude.code = {
    enable = true;
    permissions.rules = {
      Edit.deny = [ ".env" ".env.*" ];
      Bash = {
        allow = [ "go test:*" "devenv tasks:*" "devenv test" ];
        deny = [ "rm -rf:*" ];
      };
    };
  };

  devcontainer = {
    enable = true;
    settings.customizations = {
      vscode.extensions = [ "mkhl.direnv" "golang.go" ];
      zed.extensions = [ "golangci-lint" "nix" ];
    };
  };

  cachix = {
    enable = true;
    pull = [ "devenv" ];
  };
}
```
