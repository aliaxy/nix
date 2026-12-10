# Repository Guidelines

This file is the operating guide for coding agents working in this Nix
configuration repository. Keep changes declarative, small, and easy to verify.

## Overview

This repository is a Dendritic (`flake-parts` + `vic/import-tree` +
`numtide/treefmt-nix`) Nix configuration managing macOS hosts via
`nix-darwin`, Home Manager, `nix-homebrew`, and Catppuccin, with cross-platform
Home Manager modules designed to support future Linux / WSL hosts. Project
dev-shell templates live in the separate
[Sonatelle/prelude](https://github.com/Sonatelle/prelude) repo.

Current hosts are `mba-m4` (MacBook Air M4, primary) and `mbp-m1pro` (MacBook
Pro M1 Pro), owned by user `aliaxy`, built through `flake.lib.mkDarwinHost`.

## Build, Check, and Apply Commands

Run commands from the repository root. Note that Nix flakes only include
tracked or intent-to-add files in Git repositories (`git add -N modules` when
adding new files before committing).

- `nix fmt`: format and lint the tree via `treefmt-nix` (`nixfmt`,
  `deadnix`, `statix`).
- `nix flake show`: inspect exported outputs and catch basic flake issues.
- `nix flake check`: run formatting/lint checks plus host and cross-platform
  Home Manager evaluation checks (`treefmt`, `eval-mba-m4`, `eval-mbp-m1pro`,
  `eval-linux-home`).
- `nix build .#darwinConfigurations.mba-m4.system`: build the active macOS
  system closure without switching.
- `darwin-rebuild switch --flake .#mba-m4`: apply the active host
  configuration.
- `drb`: shell shortcut for rebuilding the current Darwin host, when the
  managed Fish shell is active.

For focused option checks, prefer `nix eval` before a full build, for example:

- `nix eval .#darwinConfigurations.mba-m4.config.my.darwin.dock.position --raw`
- `nix eval .#darwinConfigurations.mba-m4.config.homebrew.casks --json`

If the sandbox cannot connect to the Nix daemon, report that limitation instead
of claiming the build was verified.

## Project Structure

Every `.nix` file under `modules/` (except files or directories prefixed with
`_`) is automatically loaded as a `flake-parts` module by `vic/import-tree`.

```text
nix/
├── flake.nix                    # Inputs and single import-tree entrypoint
├── flake.lock                   # Locked input revisions
└── modules/
    ├── flake/                   # flake-parts wiring, host builders, checks, treefmt/devShell
    ├── system/                  # OS-level behavior (nix daemon, macOS defaults/Dock, homebrew engine)
    ├── packages/                # Three-channel install inventory (nix.nix, hm.nix, brew.nix)
    ├── configs/                 # Passive Home Manager configurations (+ _config / _* data files)
    ├── profiles/                # Composed presets (darwin-workstation, linux-dev)
    └── hosts/                   # Host definitions (mba-m4, mbp-m1pro) with per-machine overrides
```

## Configuration Model

- **`modules/flake/`**:
  - `parts.nix` enables `flakeModules.modules` and `treefmt-nix` across
    `aarch64-darwin`, `x86_64-linux`, and `aarch64-linux`.
  - `hosts.nix` exports `flake.lib.mkDarwinHost` and `flake.lib.mkHomeConfig`
    (ready for standalone Linux/WSL `homeConfigurations` and future `mkNixosHost`).
  - `checks.nix` automatically derives `eval-<host>` from
    `darwinConfigurations` and evaluates `eval-linux-home` (headless
    `x86_64-linux` Home Manager) to catch Darwin leaks early.
  - `devshell.nix` wires `treefmt-nix` (`nixfmt`, `deadnix`, `statix`) and
    `devShells.default`.
- **`modules/system/`**:
  - `nix.nix` sets Nix daemon flags, trusted user (`username`), binary caches,
    and `allowUnfree` for Darwin and NixOS.
  - `darwin.nix` owns macOS defaults, `my.darwin.dock.*`, primary user, and the
    Fish login shell `dscl` activation script.
  - `homebrew.nix` wires `nix-homebrew` and `my.darwin.homebrew.*`
    (`brews`, structured `casks`, `masApps`, and `exclude*`). Private-tap tokens
    belong in `~/.homebrew/brew.env` (`chmod 600`), not in Nix — rebuild
    activation does not inherit the interactive shell env (`env -i` + sudo).
- **`modules/packages/`** (what is installed, split by install channel):
  - `nix.nix`: OS-level Nix packages, fonts, and shell registration (`maple-mono`,
    `nerd-fonts.jetbrains-mono`, `mas`, `/etc/shells` Fish registration).
  - `hm.nix`: user-level Home Manager packages and `programs.*.enable` flags,
    split into `packages-headless` (cross-platform) and `packages-desktop`.
  - `brew.nix`: shared macOS `brews`, `casks` (including GUI apps configured by
    HM such as `ghostty` and `zed`), and `masApps`.
- **`modules/configs/`** (how programs are configured — passive HM modules):
  - Config files do NOT set `enable = true` (except guarded companion services
    such as `services.jankyborders = lib.mkIf config.programs.aerospace.enable`
    or `xdg.configFile."nvim"`). They stay self-contained without referencing
    `osConfig`.
  - Non-module data directories and fragments (`nvim/_config/`,
    `zed/_extensions.nix`, `zed/_languages.nix`, `zed/_settings.nix`) use `_`
    prefixes so `import-tree` ignores them.
  - `mirrors-cn.nix` is kept separate from `dev.nix` so domestic workstations
    opt in while overseas Linux hosts omit it.
- **`modules/profiles/` & `modules/hosts/`**:
  - `darwin-workstation.nix` composes `system/*`, `packages/{nix,brew}`, and
    wires HM `packages-{headless,desktop}`, `configs`, and `mirrors-cn`.
  - `linux-dev.nix` composes cross-platform `packages-headless` and `configs`.
  - `modules/hosts/<hostname>.nix` imports `darwin.workstation` and declares
    only per-host differences (e.g., `aerospace.enable`, extra brews/casks/MAS,
    Dock layout/autohide).

## Editing Rules

- Use the existing Nix style: 2-space indentation, trailing semicolons, compact
  modules, and one logical concern per file.
- Keep `modules/packages/` for installation declarations and `modules/configs/`
  for passive Home Manager settings. Do not mix `enable = true` toggles into
  passive config files (unless guarded behind the main program's `.enable`).
- Keep `homeManager` modules 100% self-contained: never reference `osConfig`,
  hardcode `/Users/aliaxy`, or include Darwin-only packages in cross-platform
  modules; gate macOS-only behaviour with `pkgs.stdenv.hostPlatform.isDarwin`.
- Prefer `flake.modules.<class>.<name>` over relative path imports across
  top-level directories. Data fragments imported via relative path inside a
  module MUST start with `_` so `import-tree` skips them.
- Keep reusable Darwin option names under `my.darwin.*`.
- Prefer declarative Nix options over imperative activation scripts.
- Keep comments short and explain intent or platform quirks, not syntax.
- Do not introduce broad refactors while making a narrow configuration change.

## Common Change Locations

- Add or remove OS-level Nix packages/services (e.g. system fonts, OS utilities):
  edit `modules/packages/nix.nix`.
- Add or remove user CLI tools / HM-enabled programs: edit
  `modules/packages/hm.nix` (`packages-headless` or `packages-desktop`).
- Add or remove shared macOS GUI apps, casks, or App Store apps: edit
  `modules/packages/brew.nix`.
- Add or exclude packages/apps for a single host: edit
  `modules/hosts/<hostname>.nix` (`my.darwin.homebrew.*` or `exclude*`).
- Change Dock, Finder, or macOS defaults: edit `modules/system/darwin.nix` or
  `my.darwin.dock.*` in `modules/hosts/<hostname>.nix`.
- Update program settings (Fish, Starship, Yazi, Ghostty, AeroSpace, Neovim,
  Zed, CLI, Git/SSH/direnv): edit `modules/configs/<name>`.
- Update Zed settings/languages/extensions: edit `modules/configs/zed/_*.nix`.
- Update Neovim Lua files: edit under `modules/configs/nvim/_config/`.
- Add a new Darwin host: create `modules/hosts/<hostname>.nix` calling
  `config.flake.lib.mkDarwinHost` (checks are auto-derived).
- Add a dev-shell template: templates live in the separate
  [Sonatelle/prelude](https://github.com/Sonatelle/prelude) repository, not
  here.

## Homebrew Rules

- Shared `casks` in `modules/packages/brew.nix` and host `casks` may be plain
  strings or attrsets (`{ name = "..."; greedy = false; }`).
- Entries with an explicit `greedy` flag override plain string entries with the
  same name regardless of module order.
- Use `excludeBrews`, `excludeCasks`, or `excludeMasApps` in host configs to
  drop shared entries for a single machine.
- Keep `nix-homebrew.inputs.brew-src.url` explicit in `flake.nix`.

## Secrets and Local State

- Never commit decrypted secrets.
- This repository currently has no SOPS wiring or tracked `secrets/` directory.
  If secrets are reintroduced, keep encrypted material only and document the
  new wiring before use.
- Do not commit generated caches or personal local state.

## Git Workflow

- Do not stage, commit, amend, reset, or revert unless the user explicitly asks.
- Before committing, show or summarize the intended commit grouping.
- **Always run `nix fmt` from the repository root before every commit.**
  Stage any formatting changes it produces (or include them in the same
  commit). Do not commit unformatted Nix.
- Use Conventional Commit subjects, matching the existing history:
  `feat(dev): ...`, `feat(darwin): ...`, `chore(flake): ...`,
  `docs(flake): ...`, `refactor(home): ...`.
- Split unrelated changes into separate commits when logical.
- Never revert user changes just to make the worktree clean.

## Validation Strategy

1. Run `nix fmt` so formatting and lints (`nixfmt`, `deadnix`, `statix`)
   stay clean.
2. Run `git diff --check` for whitespace and patch hygiene.
3. Run `nix flake show` for output-level validation.
4. Run `nix flake check` to verify `treefmt`, all Darwin host evals, and
   `eval-linux-home`.
5. Use `nix eval` for changed host options when inspecting specific outputs.
6. Run `nix build .#darwinConfigurations.mba-m4.system` before claiming the
   active system builds.
7. Only run `darwin-rebuild switch --flake .#mba-m4` when the user wants the
   configuration applied.

For visible desktop changes, mention that manual inspection may still be needed
after switching, especially for Dock, Finder, Ghostty, Zed, Aerospace, or
Homebrew cask behavior.

## Agent Notes

- Read nearby modules before editing; every non-`_` `.nix` file under
  `modules/` is loaded automatically by `import-tree`.
- Prefer `rg` and `rg --files` for exploration.
- Preserve the user's current worktree, including untracked files.
- When validation cannot run because of sandbox, daemon, or network limits,
  report the exact blocker and what was verified instead.
- Keep responses concise and concrete.
