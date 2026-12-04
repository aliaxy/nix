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
