# Per-Language LSP & Toolchain Recipes (`devenv 2.4.0+`)

## Architecture: Two-Layer Decoupling

- **Global editor (`~/nix`)**: owns LSP choice (e.g., `gopls` + `golangci-lint`, `typescript-ls` (`tsgo`) + `biome` / `vtsls` for Vue, `ruff` + `ty`, `tombi`, `docker-language-server` + `dockerfile-language-server`, `rumdl`) and UX preferences (`inlay_hints`, `usePlaceholders`, `organizeImports`), **without** hardcoding project lint rules.
- **Project `devenv`**: supplies exact `/nix/store` toolchain & LSP binaries (gated by `!config.container.isBuilding`) plus rule files (`.golangci.yml`, `biome.json`, `ruff.toml`) as the single source of truth for editor LSPs, `treefmt`, `git-hooks`, and CI.

## Universal Config LSPs & `treefmt` Export

`treefmt-nix` does **not** put enabled formatters on `$PATH` automatically. Export `config.treefmt.config.build.programs` plus lightweight schema LSPs in dev-only `packages`:

```nix
{ pkgs, lib, config, ... }: {
  packages = lib.optionals (!config.container.isBuilding) (
    [ pkgs.yaml-language-server ]
    ++ lib.attrValues config.treefmt.config.build.programs
  );
}
```

This exposes `nixfmt`, `gofumpt`, `biome`, `yamlfmt`, `tombi`, `rumdl`, and `yaml-language-server` on `$PATH` for Zed/Neovim via `direnv`.

## Go (`gopls` + `golangci-lint`)

```nix
{ pkgs, lib, config, ... }: {
  languages.go = {
    enable = true;
    delve.enable = true;
    lsp.enable = true; # provides gopls
  };

  packages = lib.optionals (!config.container.isBuilding) [
    pkgs.golangci-lint
    pkgs.golangci-lint-langserver # required by Zed golangci-lint extension
  ];
}
```

Pair with `.golangci.yml` generated via `files.".golangci.yml"` (`version = "2";`).

## TypeScript / JavaScript / TSX (`tsgo` + `biome`)

`devenv` defaults `languages.typescript.lsp.package` to `pkgs.typescript-language-server` (nixpkgs renamed `typescript-go` to `pkgs.typescript` 7.x native Go compiler). Notice `zed-extensions/tsgo` (`typescript-ls`) does **not** call `Worktree::which` to search `$PATH`—it only skips npm update checks and downloads when `lsp."typescript-ls".binary.path` is set explicitly (for Vue repos using `vue-language-server`, use `pkgs.vtsls` instead):

```nix
{ pkgs, ... }: {
  languages.javascript.enable = true;
  languages.typescript = {
    enable = true;
    lsp.package = pkgs.typescript; # 7.x native Go compiler; use pkgs.vtsls for Vue repos
  };

  # zed-extensions/tsgo (`typescript-ls`) does not search $PATH; point binary.path
  # directly at pkgs.typescript/bin/tsc so Zed skips npm update checks/downloads.
  files.".zed/settings.json".json.lsp."typescript-ls".binary = {
    path = "${pkgs.typescript}/bin/tsc";
    arguments = [ "--lsp" "--stdio" ];
  };
}
```

## Python (`ty` + `ruff`)

`devenv` defaults `languages.python.lsp.package` to `pkgs.pyright`. Override it to `pkgs.ty`, and enable `treefmt.config.programs.ruff-format` / `ruff-check` (or add `pkgs.ruff`). In Zed `Python.language_servers`, exclude `"!pyrefly"` alongside `"!basedpyright"` / `"!pyright"` / `"!pylsp"` so Zed does not launch `pyrefly` alongside `ty`.

When using `uv`, setting `uv.enable = true` alone only exports `UV_PROJECT_ENVIRONMENT` (`.devenv/state/venv`) without activating or exporting `VIRTUAL_ENV`, causing `ty` to fall back to system/`~/.local/share/uv/python/` and fail to resolve installed packages. Always pair `uv.enable = true` with `venv.enable = true` (and `uv.sync.enable = true` + `directory` when `pyproject.toml` lives in a subdirectory):

```nix
{ pkgs, ... }: {
  languages.python = {
    enable = true;
    directory = "./py-labs"; # omit when pyproject.toml is at repo root
    lsp.package = pkgs.ty;
    venv.enable = true;
    uv = {
      enable = true;
      sync = {
        enable = true;
        allExtras = true; # optional
      };
    };
  };
}
```

> **Zed Python toolchain cache**: Zed persists the last selected Python interpreter per workspace/subpath in its local SQLite DB (`toolchains`) and passes it to `ty`, overriding `VIRTUAL_ENV`. If a repo was opened in Zed before enabling `venv.enable = true`, run `toolchain: select` (or click the status-bar Python version) once to switch to `.devenv/state/venv/bin/python`.

## Rust (`rust-analyzer`)

`languages.rust.enable = true;` includes `rustc`, `cargo`, `clippy`, `rustfmt`, and `rust-analyzer` in its default `components`.

## C / C++ (`clangd`)

`languages.cplusplus` enables `clang-tools` (which already ships `clangd`) plus `pkgs.ccls` via `lsp.enable = true`. Disable `lsp.enable` so only `clangd` is exposed:

```nix
{ ... }: {
  languages.cplusplus = {
    enable = true;
    lsp.enable = false; # clang-tools already provides clangd
  };
}
```

## Docker (`docker-language-server` + `dockerfile-language-server`)

Docker's official Go `docker-language-server` provides Docker Compose completions and BuildKit/Buildx diagnostics, but does **not** provide Dockerfile instruction/flag completions. Pair both packages in dev-only `packages` (Zed's `dockerfile` extension discovers `docker-langserver` on `$PATH` via `Worktree::which`, skipping npm installs), and set `lsp."docker-language-server".initialization_options.dockerfileExperimental.removeOverlappingIssues = true` in global Zed settings to suppress duplicate diagnostics:

```nix
{ pkgs, lib, config, ... }: {
  packages = lib.optionals (!config.container.isBuilding) [
    pkgs.docker-language-server
    pkgs.dockerfile-language-server
  ];
}
```

## Flake / NixOS / nix-darwin `.zed/settings.json` (`nixd`)

Keep `nixd` option evaluation project-scoped (avoid hardcoding `/Users/<user>/nix` in global Zed settings) using relative `git+file://` + `toString ./.` (the `git+file://` prefix prevents `.git/fsmonitor--daemon.ipc` socket errors):

```json
{
  "lsp": {
    "nixd": {
      "settings": {
        "nixd": {
          "nixpkgs": {
            "expr": "import (builtins.getFlake (\"git+file://\" + toString ./.)).inputs.nixpkgs { }"
          },
          "options": {
            "nix-darwin": {
              "expr": "(builtins.getFlake (\"git+file://\" + toString ./.)).darwinConfigurations.<host>.options"
            },
            "home-manager": {
              "expr": "(builtins.getFlake (\"git+file://\" + toString ./.)).darwinConfigurations.<host>.options.home-manager.users.type.getSubOptions []"
            }
          }
        }
      }
    }
  }
}
```

## devenv Project `.zed/settings.json` (`nixd` Completion)

Generate `.zed/settings.json` declaratively via `files` so `nixd` gets full `pkgs.*` and `devenv` (`services.*`, `processes.*`, `tasks.*`, `treefmt.*`, `languages.*`) completions locked to `devenv.lock` (also add `".zed/**"` to `treefmt.config.settings.global.excludes` and `.zed/settings.json` to `.gitignore`):

```nix
{ ... }: {
  files.".zed/settings.json" = {
    copyMode = "copy";
    json = {
      lsp.nixd.settings.nixd = {
        nixpkgs.expr = ''let resolved = import ./.devenv/bootstrap/resolve-lock.nix { src = ./.; lockFilePath = ./devenv.lock; system = builtins.currentSystem; }; in import resolved.inputs.nixpkgs { system = builtins.currentSystem; }'';
        options.devenv.expr = ''let resolved = import ./.devenv/bootstrap/resolve-lock.nix { src = ./.; lockFilePath = ./devenv.lock; system = builtins.currentSystem; }; pkgs = import resolved.inputs.nixpkgs { system = builtins.currentSystem; }; in (pkgs.lib.evalModules { specialArgs = { inherit pkgs; inherit (resolved) inputs; }; modules = [ "''${resolved.inputs.devenv}/top-level.nix" ]; }).options'';
      };
    };
  };
}
```
