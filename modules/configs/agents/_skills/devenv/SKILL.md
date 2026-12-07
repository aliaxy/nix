---
name: devenv
description: >-
  Design, scaffold, modularize, and troubleshoot devenv 2.x developer environments
  (devenv.yaml, devenv.nix, native services, process manager with Pingora proxy,
  DAG tasks, files/treefmt/git-hooks/claude.code/devcontainer, secretspec, profiles,
  outputs/containers, Go/multi-language setups, and direnv/Zed/Home Manager integration).
  Use whenever creating, extending, debugging, or verifying a devenv-based dev environment.
---

# devenv 2.x Workflow & Architecture Guide

Use this skill when building or debugging declarative developer environments with **devenv 2.x** (`devenv.yaml` + `devenv.nix`). Read only the relevant reference file on demand:

| Topic | Reference |
| :--- | :--- |
| `devenv.yaml`, `secretspec.toml`, `.envrc`, `devenv.local.nix`, `services.nix` | [core-and-services.md](./references/core-and-services.md) |
| `processes.nix` (Pingora proxy, ports, ready, watch), `tasks.nix`, `scripts` | [processes-and-tasks.md](./references/processes-and-tasks.md) |
| `quality.nix` (`files`, `treefmt`, `git-hooks`, `difftastic`, `claude.code`, `devcontainer`, `cachix`) | [quality-and-ai.md](./references/quality-and-ai.md) |
| `delivery.nix` (`lib.fileset`, Go `vendorHash`, `outputs`, `containers`, `profiles`) | [delivery-and-profiles.md](./references/delivery-and-profiles.md) |
| Home Manager + `direnv` + Zed integration & `devenv` CLI quick reference | [editor-and-cli.md](./references/editor-and-cli.md) |

## 1. Recommended Modular Layout

Split anything beyond a trivial single-language setup into focused files imported from `devenv.yaml`:

```text
<project-root>/
├── devenv.yaml               # inputs (with follows: nixpkgs), imports, allow_unfree, clean, secretspec
├── devenv.lock               # committed lockfile managed by `devenv update`
├── devenv.nix                # name, overlays, primary languages, packages, dotenv, env, enterShell, enterTest
├── devenv.local.nix.example  # committed template; users copy to gitignored `devenv.local.nix`
├── secretspec.toml           # committed secret schema (no secret values)
├── .envrc                    # `use devenv` for direnv + editor LSP discovery (Zed/VS Code)
└── devenv/
    ├── services.nix          # native services.* + dynamic port env exports
    ├── processes.nix         # process.proxy + processes.* (ports, ready, watch, restart, shutdown)
    ├── tasks.nix             # DAG tasks.* (status, execIfModified, before/after) + scripts.*
    ├── quality.nix           # files.*, treefmt, git-hooks, difftastic, claude.code, devcontainer, cachix
    └── delivery.nix          # lib.fileset.toSource, outputs.*, containers.*, profiles.*
```

- Subdirectory modules (e.g. `loadtest/devenv.nix`, `web/devenv.nix`) can be imported cleanly by directory path (`- ./loadtest` in `devenv.yaml`).
- Gate dev-only tools out of production OCI layers with `lib.optionals (!config.container.isBuilding) [ ... ]`.

## 2. Schema Inspection Rule (Never Guess Options)

`devenv 2.x` evolves quickly. Before using an unfamiliar module or option, inspect the locked modules directly from `devenv.lock` (`nodes.devenv.locked`) or evaluate with `devenv info`:

```bash
# Inspect exact option definitions bundled with the project's locked devenv rev
DEVENV_SRC=$(nix eval --raw --expr '(builtins.fetchTree {
  type = "github"; owner = "cachix"; repo = "devenv";
  rev = "<rev-from-devenv.lock>"; narHash = "<narHash-from-devenv.lock>";
}).outPath')
ls "$DEVENV_SRC/src/modules" "$DEVENV_SRC/src/modules/services" "$DEVENV_SRC/src/modules/integrations"
```

## 3. Critical Pitfalls & Guardrails

### `direnv` + Zed / GUI Editors + Home Manager
- GUI editors (Zed `load_direnv = "direct"` / VS Code direnv extension) invoke `direnv export json`, **not** `devenv hook fish`.
- In Home Manager, `programs.devenv.enable*Integration` defaults to `config.home.shell.enableShellIntegration` (**`true`**). To route auto-activation through `direnv` without dual activation, explicitly set `enableBashIntegration = false; enableFishIntegration = false; enableNushellIntegration = false; enableZshIntegration = false;` on `programs.devenv`.
- **Never** run bare `eval "$(devenv direnvrc)"` at the top level of `~/.config/direnv/direnvrc`: `devenv direnvrc` redefines `_nix_direnv_preflight` and `_nix_import_env` with signatures incompatible with `nix-direnv` (`hm-nix-direnv.sh`), breaking `use flake` projects. Wrap it inside a lazy `use_devenv()` function instead (see [editor-and-cli.md](./references/editor-and-cli.md)).
- After updating `devenv.nix` tools when an editor was launched without `.envrc`, fully quit (`Cmd + Q` on macOS) and relaunch the editor so stale `DEVENV_ROOT` / `PATH` variables are cleared.

### Dynamic Ports & `process.proxy`
- Wire `config.processes.<name>.ports.<port>.value` into `env` so apps never hardcode ports when another project occupies defaults (e.g., `5432`, `6379`, `4222`, `8080`).
- `services.postgres` listens only on Unix sockets unless `listen_addresses` is non-empty (e.g., `"127.0.0.1"`), which enables TCP and dynamic port allocation (`PGHOST` / `PGPORT`).
- `process.proxy.enable = true` uses the built-in Pingora HTTP reverse proxy (`*.localhost` routed by HTTP `Host` header). TCP database protocols (PostgreSQL, Redis, NATS) cannot route over HTTP `Host`—connect via `127.0.0.1:<allocated-port>` or exported `PG*` / `REDIS_ADDR` / `NATS_ADDR` env vars.

### Nix Submodules & Multiline Strings
- Path literals inside `devenv/*.nix` resolve relative to `devenv/`, so project root paths must use `../` (e.g., `../cmd/api`, `../go.mod`).
- Escape bash/JS `${var}` interpolations inside Nix `'' ... ''` strings as `''${var}`.

### Native `watch` & `go get` Ordering
- Adding a new Go import before running `go get` while `devenv up` is watching causes immediate rebuild failures until `restart.max` triggers `gave up (crash loop)`. Run `go get` first, or recover stalled processes with `devenv processes restart <name>`.

### `treefmt`, `git-hooks` (`prek`), & `claude.code`
- `treefmt` attaches `devenv:treefmt:run` before `devenv:enterShell`: configure `treefmt.config.settings.global.excludes` for `.devenv/**`, `.direnv/**`, `.claude/**`, `.devcontainer/**`, `.pre-commit-config.yaml`, `*.lock`, and generated files.
- `treefmt-nix` does **not** add enabled formatter binaries to `$PATH` by default: export `lib.attrValues config.treefmt.config.build.programs` into `packages` (gated with `!config.container.isBuilding`) so editors via `direnv` use the exact same Nix binaries without downloading plugins.
- `git-hooks` (`prek`) runs `devenv:git-hooks:run` automatically before `devenv:enterTest`:
  - Requires a Git repo (`git init` + `git add -N` on new files).
  - Exclude `^\.envrc$` from `shellcheck` (`SC2148`).
  - `golangci-lint` v2.x requires `version: "2"` in `.golangci.yml`.
- **Do not** set `claude.code.hooks.git-hooks-run.enable = true;`—`git-hooks-run` is an option with a default attrset containing `command`, so assigning `{ enable = true; }` wipes out `command` and fails evaluation. Leave it unset; it auto-enables when `git-hooks` is active.

### `secretspec`
- Configured in `devenv.yaml` (`secretspec: { enable, provider, profile }`) + `secretspec.toml`; `config.secretspec.*` is **read-only** inside `devenv.nix`.
- With `provider: dotenv`, `.env` must exist on disk before evaluation.
- `secretspec` defaults `require_reason` to `"agents"`; in dev/demo templates where coding agents run `devenv` commands automatically, set `require_reason = false` under `[project]` in `secretspec.toml` (or pass `SECRETSPEC_REASON`).

### `outputs` & `containers` (Especially Go + macOS)
- Filter `src` with `lib.fileset.toSource` (include only `go.mod`, `go.sum`, `cmd`, `internal`, etc.) so `.env` and `.devenv` never enter `/nix/store`.
- When introducing third-party Go modules: add `../go.sum` (`git add -N go.sum`) and replace `vendorHash = null;` with a shared `vendorHash` (`lib.fakeHash` -> `devenv build outputs.<name>` -> paste `got: sha256-...`).
- `containers.*` produces **Linux** OCI images (`aarch64-linux`/`x86_64-linux`). On macOS (`aarch64-darwin`), `devenv container build` requires a Linux CI runner, remote Linux builder, or `nix.linux-builder.enable = true;` in `nix-darwin`.

## 4. Verification & Troubleshooting Runbook

Run in order after creating or modifying a `devenv` setup:

```bash
# 1. Stage intent for new files (without committing) so Nix & git-hooks see them
git add -N devenv.yaml devenv.nix devenv/ ...

# 2. Lock inputs and validate evaluation across base + every profile
devenv update
devenv info
devenv --profile <name> info

# 3. Verify toolchain, linter, task caching, and Nix package outputs
devenv shell -- golangci-lint run ./...
devenv tasks run <build-task>   # run twice to confirm execIfModified cache hit
devenv build outputs.<name>

# 4. Run full end-to-end integration tests
# Add `--override-dotfile` if `devenv up` is already running in another terminal!
devenv test --no-tui -v
```

For inspecting or recovering a running `devenv up` session:
- `devenv processes list` — inspect process states and ports
- `devenv processes logs <name> --lines 30` — inspect stderr/stdout of crashed or ready processes
- `devenv processes restart <name>` — restart a `gave up (crash loop)` process
- `devenv processes down` — cleanly shut down background process manager
