# Core Bootstrap, Secrets & Native Services

## 1. `devenv.yaml`

```yaml
# yaml-language-server: $schema=https://devenv.sh/devenv.schema.json
inputs:
  nixpkgs:
    url: github:cachix/devenv-nixpkgs/rolling
  git-hooks:
    url: github:cachix/git-hooks.nix
    inputs:
      nixpkgs:
        follows: nixpkgs
  treefmt-nix:
    url: github:numtide/treefmt-nix
    inputs:
      nixpkgs:
        follows: nixpkgs
  nix2container:
    url: github:nlewo/nix2container
    inputs:
      nixpkgs:
        follows: nixpkgs
  mk-shell-bin:
    url: github:rrbutani/nix-mk-shell-bin

imports:
  - ./devenv/services.nix
  - ./devenv/processes.nix
  - ./devenv/tasks.nix
  - ./devenv/quality.nix
  - ./devenv/delivery.nix
  - ./loadtest

allow_unfree: true
allow_unsupported_system: false

clean:
  enabled: false
  keep:
    - HOME
    - USER
    - TERM
    - SSH_AUTH_SOCK

secretspec:
  enable: true
  provider: dotenv # switch to keyring / 1password / sops without editing devenv.nix
  profile: default
```

## 2. `secretspec.toml` + `.envrc` + `devenv.local.nix.example`

```toml
# secretspec.toml (committed)
[project]
name = "myapp"
revision = "1.0"
require_reason = false # optional: omit or set "agents" when strict prompt audit is desired

[profiles.default]
APP_SECRET = { description = "Signing secret", required = true }
```

```bash
# .envrc (committed)
use devenv
```

```nix
# devenv.local.nix.example (committed; copy to gitignored `devenv.local.nix`)
{ pkgs, lib, ... }: {
  # env.LOG_LEVEL = lib.mkForce "debug";
  # packages = [ pkgs.pgcli ];
  # processes.api.ports.http.allocate = lib.mkForce 18080;
}
```

## 3. `devenv/services.nix` (Native Services + Dynamic Port Wiring)

```nix
{ config, ... }: {
  services.postgres = {
    enable = true;
    listen_addresses = "127.0.0.1"; # required for TCP + dynamic port allocation
    port = 5432;
    initialDatabases = [ { name = "appdb"; } ];
    settings = {
      max_connections = 200;
      shared_buffers = "128MB";
      log_min_duration_statement = 100;
    };
  };

  services.redis = {
    enable = true;
    port = 6379;
    extraConfig = ''
      maxmemory 128mb
      maxmemory-policy allkeys-lru
    '';
  };

  services.nats = {
    enable = true;
    port = 4222;
    jetstream = {
      enable = true;
      maxMemory = "256M";
      maxFileStore = "1G";
    };
    monitoring = {
      enable = true;
      port = 8222;
    };
  };

  env = {
    PGDATABASE = "appdb";
    REDIS_PORT = toString config.processes.redis.ports.main.value;
    REDIS_ADDR = "127.0.0.1:${toString config.processes.redis.ports.main.value}";
    NATS_ADDR = "127.0.0.1:${toString config.processes.nats.ports.main.value}";
  };
}
```
