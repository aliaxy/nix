# Processes, Pingora Proxy, DAG Tasks & Scripts

## 1. `devenv/processes.nix` (Native Process Manager + Pingora HTTP Proxy)

```nix
{ config, ... }: {
  process.proxy.enable = true;

  processes.api = {
    exec = "exec go run ./cmd/api";
    ports.http.allocate = 8080;
    proxy.hostname = "api.myapp.localhost";
    env.API_ADDR = "127.0.0.1:${toString config.processes.api.ports.http.value}";
    after = [
      "devenv:processes:postgres"
      "devenv:processes:redis"
      "devenv:processes:nats"
      "app:seed"
    ];
    ready = {
      http.get = {
        port = config.processes.api.ports.http.value;
        path = "/healthz";
      };
      initial_delay = 1;
      period = 2;
      probe_timeout = 2;
      failure_threshold = 20;
    };
    watch = {
      paths = [
        ../cmd/api
        ../internal
      ];
      extensions = [ "go" ];
    };
    restart = {
      on = "on_failure";
      max = 5;
    };
    shutdown = {
      signal = 15;
      grace = 5;
    };
  };

  env = {
    API_PORT = toString config.processes.api.ports.http.value;
    API_URL = "http://127.0.0.1:${toString config.processes.api.ports.http.value}";
  };
}
```

## 2. `devenv/tasks.nix` (DAG Tasks + Scripts)

```nix
{ pkgs, ... }: {
  tasks = {
    "app:migrate" = {
      description = "Apply PostgreSQL schema migrations idempotently";
      after = [ "devenv:processes:postgres" ];
      status = ''psql -Atq -c "SELECT to_regclass('public.orders')" | grep -qx orders'';
      exec = ''psql -v ON_ERROR_STOP=1 -f "$DEVENV_ROOT/migrations/001_init.sql"'';
      showOutput = true;
    };

    "app:seed" = {
      description = "Seed initial data before app processes start";
      after = [ "app:migrate" "devenv:processes:redis" ];
      before = [ "devenv:processes:api" ];
      exec = ''echo "Seeding complete"'';
      showOutput = true;
    };

    "app:build" = {
      description = "Build binaries only when source files change";
      exec = ''
        mkdir -p "$DEVENV_ROOT/bin"
        go build -o "$DEVENV_ROOT/bin/api" ./cmd/api
      '';
      execIfModified = [ "go.mod" "go.sum" "cmd/api/main.go" ];
      showOutput = true;
    };
  };

  scripts.api-health = {
    description = "Check API health endpoint";
    packages = [ pkgs.curl pkgs.jq ];
    exec = ''curl -fsS "$API_URL/healthz" | jq .'';
  };
}
```
