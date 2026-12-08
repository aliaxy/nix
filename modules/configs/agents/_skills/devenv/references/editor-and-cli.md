# Home Manager, direnv, Zed Integration & CLI Reference

## 1. Home Manager + `direnv` + Zed Integration

```nix
# Inside Home Manager user config:
programs.direnv = {
  enable = true;
  enableFishIntegration = true;
  nix-direnv.enable = true;

  # Load `devenv direnvrc` lazily inside use_devenv() so it never overwrites
  # nix-direnv helpers in `use flake` projects.
  stdlib = lib.mkIf config.programs.devenv.enable ''
    use_devenv() {
      export DEVENV_BIN="''${DEVENV_BIN:-${lib.getExe config.programs.devenv.package}}"
      eval "$("$DEVENV_BIN" direnvrc)"
      use_devenv "$@"
    }
  '';
};

# Explicitly disable HM shell integrations (they default to true)
programs.devenv = {
  enable = true;
  enableBashIntegration = false;
  enableFishIntegration = false;
  enableNushellIntegration = false;
  enableZshIntegration = false;
};
```

In Zed `settings.json`, set `"load_direnv": "direct"` (works from Spotlight/Dock without launching Zed from terminal).

> **Home Manager `mutableUserSettings` note**: `programs.zed-editor` defaults to `mutableUserSettings = true` (recursive JSON merge `$dynamic * $static`), which replaces arrays but **never deletes removed object keys** (e.g., `auto_install_extensions.<ext>` or removed `languages.*` fields). After removing an extension or language option in Nix, remove the stale key from `~/.config/zed/settings.json` (or `rm ~/.config/zed/settings.json` before rebuilding) and uninstall the cached extension in Zed so Zed does not auto-reinstall it.

## 2. Essential `devenv` CLI Quick Reference

| Command | Purpose |
| :--- | :--- |
| `devenv init --include-envrc` | Scaffold `devenv.yaml`, `devenv.nix`, `.gitignore`, `.envrc` |
| `devenv update` | Update `devenv.lock` inputs |
| `devenv info` | Print evaluated inputs, env, files, packages, processes, scripts, tasks |
| `devenv shell [-- <cmd>]` | Enter shell or run single command in environment |
| `devenv up [-d]` | Start services and processes (foreground TUI / detached) |
| `devenv processes list \| logs \| restart \| down` | Inspect, tail logs, recover, or stop managed processes |
| `devenv tasks run <name>` | Run task(s) respecting DAG and `execIfModified` cache |
| `devenv test [--override-dotfile] [--no-tui] [-v]` | Boot services, run git-hooks + `enterTest`, shut down cleanly |
| `devenv build outputs.<name>` | Build Nix package outputs cleanly |
| `devenv --profile <name> <cmd>` | Run any command under a specific profile (`-P` shorthand) |
| `devenv --option <attr:type> <val> shell` | Ad-hoc config override without editing files |
| `devenv gc` | Reclaim unused `/nix/store` generations |
