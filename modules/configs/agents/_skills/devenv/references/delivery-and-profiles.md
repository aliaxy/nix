# Package Outputs, OCI Containers & Profiles

## `devenv/delivery.nix` (`outputs`, `containers`, `profiles`)

```nix
{ pkgs, lib, config, ... }:
let
  goSrc = lib.fileset.toSource {
    root = ../.;
    fileset = lib.fileset.unions [
      ../go.mod
      ../go.sum
      ../cmd
      ../internal
    ];
  };
  vendorHash = "sha256-AAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAAA="; # replace via lib.fakeHash
in
{
  outputs.api = pkgs.buildGoModule {
    pname = "api";
    version = "0.1.0";
    src = goSrc;
    inherit vendorHash; # use null when zero external deps or vendored
    subPackages = [ "cmd/api" ];
    meta.mainProgram = "api";
  };

  containers.api = {
    name = "api";
    version = "0.1.0";
    copyToRoot = [ config.outputs.api ];
    startupCommand = "${config.outputs.api}/bin/api";
  };

  profiles = {
    observability.module = {
      services.prometheus = {
        enable = true;
        port = 9090;
        scrapeConfigs = [
          {
            job_name = "api";
            static_configs = [
              { targets = [ "127.0.0.1:${toString config.processes.api.ports.http.value}" ]; }
            ];
          }
        ];
      };
      processes.prometheus.proxy.hostname = "prometheus.myapp.localhost";
    };

    bench.module.packages = [ pkgs.k6 ];

    full = {
      extends = [ "observability" "bench" ];
      module.env.APP_PROFILE = "full";
    };

    ci.module = {
      env = {
        CI = "true";
        CGO_ENABLED = "0";
      };
      difftastic.enable = lib.mkForce false;
      claude.code.enable = lib.mkForce false;
    };
  };
}
```

## Using Profiles (`devenv [GLOBAL OPTIONS] <COMMAND>`)

`--profile` (`-P`) is a **global option** placed **before** the action subcommand—selecting *which configuration* to load is orthogonal to *what action* to run:

```text
devenv [--profile <name> ...] <command>
       ──────────────────────  ─────────
       which profile(s)        what action
```

- Repeat `-P` / `--profile` to stack multiple profiles on the fly (e.g., `devenv -P observability -P bench up`), or compose reusable bundles in Nix via `profiles.<name>.extends`.
- `.envrc` forwards global flags directly (`use devenv --profile <name>`), and gitignored `devenv.local.yaml` can override `devenv.yaml` settings locally alongside `devenv.local.nix`.

| Action Subcommand | What It Does | Typical Profile Pairing |
| :--- | :--- | :--- |
| `up` | Start all enabled `services.*` and `processes.*` | `observability` / `full` (adds Prometheus/OTel services) |
| `shell` | Enter shell with profile packages & env (no background services) | `bench` (adds `k6` CLI without extra services) |
| `test` | Boot services, run git-hooks + `enterTest`, shut down cleanly | `ci` (strips local tools, sets `CI=true` / `CGO_ENABLED=0`) |
| `info` | Print evaluated packages, env, services, and tasks without starting anything | Any profile (preview what a profile adds before running it) |
| `tasks run <t>` / `build` / `eval` | Run DAG tasks, build `outputs.*`, or inspect Nix attributes under that profile | Any profile (e.g., `devenv -P full eval env`) |
