# Nix System Configuration

A modular, Dendritic (`flake-parts` + `import-tree` + `treefmt-nix`) Nix
configuration for managing macOS via `nix-darwin`, Home Manager,
`nix-homebrew`, and Catppuccin, with cross-platform Home Manager modules ready
for Linux / WSL hosts.

## 📂 Repository Structure

Every `.nix` file under `modules/` (unless prefixed with `_`) is automatically
imported as a `flake-parts` module via `vic/import-tree`:

- **`flake.nix`**: Inputs and single `import-tree ./modules` entrypoint.
- **`modules/flake/`**: Flake-parts wiring (`parts.nix`), host/Home Manager
  constructors (`hosts.nix`), automated host & cross-platform evaluation checks
  (`checks.nix`), and `treefmt-nix` formatting/linting + `devShell`
  (`devshell.nix`).
- **`modules/system/`**: OS-level behavior without software lists:
  - `nix.nix`: Nix daemon settings, trusted users, Cachix binary caches.
  - `darwin.nix`: macOS defaults, `my.darwin.dock.*`, primary user, Fish login shell.
  - `homebrew.nix`: `nix-homebrew` engine and `my.darwin.homebrew.*` merge/exclude logic.
- **`modules/packages/`**: Single source of truth for **what is installed**, split
  across the three installation channels:
  - `nix.nix`: OS-level Nix (`maple-mono`, `nerd-fonts.jetbrains-mono`, `mas`, Fish registration).
  - `hm.nix`: Home Manager CLI packages and `programs.*.enable` toggles
    (`packages-headless` cross-platform + `packages-desktop`).
  - `brew.nix`: Shared macOS Homebrew formulae, casks (including GUI apps
    configured by HM such as Ghostty and Zed), and Mac App Store apps.
- **`modules/configs/`**: Passive Home Manager configurations (**how programs are
  configured**). Config files remain self-contained and only take effect when
  enabled in `packages/hm.nix` or a host:
  - `base.nix` (`stateVersion`, Catppuccin `macchiato` + `lavender`, Darwin HM bridge),
    `mirrors-cn.nix`, `cli.nix`, `dev.nix`, `fish.nix`, `starship.nix`, `yazi.nix`,
    `ghostty.nix`, `aerospace.nix`, `nvim/` (`_config/` Lua tree), and `zed/`
    (Delta-only `_settings.nix`, `_languages.nix`, `_extensions.nix`).
- **`modules/profiles/`**: Composed presets (`darwin-workstation.nix`, `linux-dev.nix`).
- **`modules/hosts/`**: Machine-specific overrides (`mba-m4.nix`, `mbp-m1pro.nix`).

## 🚀 Getting Started

### Prerequisites

- Install [Nix](https://nixos.org/download.html)
- Enable experimental features (`nix-command` and `flakes`)

### Apply Configuration (macOS)

To build and switch to a host configuration for the first time:

```bash
nix run nix-darwin -- switch --flake .#<hostname>
```

After `nix-darwin` is installed, rebuild with:

```bash
darwin-rebuild switch --flake .#<hostname>
```

Available hosts:

| Hostname | Machine |
|---|---|
| `mba-m4` | MacBook Air (M4) |
| `mbp-m1pro` | MacBook Pro (M1 Pro) |

When the managed `fish` shell is active, `drb` rebuilds and switches the current
Darwin host. Additional shortcuts include `nfu` (`nix flake update`), `nfl`
(`nix flake lock`), and `nfc` (`nix flake check`).

## 🛠️ Architecture Highlights

- **Installation vs Configuration Separation**: Install lists live exclusively in
  `modules/packages/{nix,hm,brew}.nix` (and host overrides in `modules/hosts/`),
  while `modules/configs/` holds passive Home Manager configurations.
- **Self-Contained Home Manager**: `homeManager` modules never depend on
  `osConfig` or macOS-only packages (`mas` lives in `packages/nix.nix`, China
  mirrors live in optional `mirrors-cn.nix`), verified on every `nix flake check`
  via `eval-linux-home`.
- **Single-Source Host Derivation**: `modules/hosts/<name>.nix` builds atop
  `darwin.workstation` and `mkDarwinHost`, declaring only host-specific apps,
  window manager toggles (`aerospace`), and Dock layout.
- **Declarative Everything**:
  - Mac apps and casks are managed via `nix-homebrew`. Private GitHub taps
    need `HOMEBREW_GITHUB_API_TOKEN` in `~/.homebrew/brew.env` (not in Nix),
    because `darwin-rebuild` activation does not inherit shell environment
    variables.
  - System preferences are managed via `nix-darwin`.
  - Dev tools, CLI apps, editor settings, and dotfiles are managed via
    Home Manager.
  - Project language toolchains live in
    [Sonatelle/prelude](https://github.com/Sonatelle/prelude), initialized with
    `mkdev` (`default`, `go`, `rust`, `python`).
