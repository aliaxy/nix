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

In Zed `settings.json`, set `"load_direnv": "direct"` (works from Spotlight/Dock without launching Zed from terminal). `use devenv` forwards global flags (e.g. `use devenv --profile <name>`) and watches both `devenv.local.nix` and `devenv.local.yaml`.

> **Home Manager `mutableUserSettings` note**: `programs.zed-editor` defaults to `mutableUserSettings = true` (recursive JSON merge `$dynamic * $static`), which replaces arrays but **never deletes removed object keys** (e.g., `auto_install_extensions.<ext>` or removed `languages.*` fields). After removing an extension or language option in Nix, remove the stale key from `~/.config/zed/settings.json` (or `rm ~/.config/zed/settings.json` before rebuilding) and uninstall the cached extension in Zed so Zed does not auto-reinstall it.

## 2. Essential `devenv` CLI Quick Reference

Syntax: `devenv [GLOBAL OPTIONS] <COMMAND>` — global options always precede the subcommand and compose freely with any action.

### Subcommands

| Command | Purpose |
| :--- | :--- |
| `devenv init --include-envrc` | Scaffold `devenv.yaml`, `devenv.nix`, `.gitignore`, `.envrc` |
| `devenv update` | Update `devenv.lock` inputs |
| `devenv search <query>` | Search packages and options in locked `nixpkgs` / `devenv` |
| `devenv info` | Print evaluated inputs, env, files, packages, processes, scripts, tasks |
| `devenv eval <attr>` | Evaluate any attribute in `devenv.nix` and return JSON |
| `devenv repl` | Open interactive Nix REPL for inspecting `devenv` config |
| `devenv shell [-- <cmd>]` | Enter shell or run a single command in the environment |
| `devenv up [-d]` / `devenv down` | Start (`up`) or stop (`down`) the process manager and all services |
| `devenv processes list \| logs \| restart \| down` | Inspect, tail logs, recover, or stop managed processes |
| `devenv tasks run <name>` | Run task(s) respecting DAG and `execIfModified` cache |
| `devenv test [--override-dotfile] [--no-tui] [-v]` | Boot services, run git-hooks + `enterTest`, shut down cleanly |
| `devenv build outputs.<name>` | Build Nix package outputs cleanly |
| `devenv gc` | Reclaim unused `/nix/store` generations |

### Global Options (Place Before `<COMMAND>`)

| Option | Purpose |
| :--- | :--- |
| `-P, --profile <name>` | Activate one or more profiles (repeatable: `-P a -P b`) for any subcommand |
| `-O, --option <attr:type> <val>` | Ad-hoc typed override (`string`/`int`/`bool`/`pkg`/`pkgs`; suffix `!` replaces list) |
| `-c, --clean [<VARS>]` | Ignore host env vars except optional comma-separated allowlist |
| `--refresh-eval-cache` / `--no-eval-cache` | Force refresh or bypass Nix evaluation cache when debugging stale state |
| `--refresh-task-cache` | Force re-execution of cached DAG tasks (`execIfModified` / `status`) |
| `--secretspec-provider <p>` / `--secretspec-profile <n>` | Override `secretspec` provider or profile without editing `devenv.yaml` |
| `--offline` / `--no-tui` / `-v` / `-q` | Offline mode, disable TUI (scripts/CI), verbose or quiet logs |
