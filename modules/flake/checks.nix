# Automated evaluation checks derived from configurations + cross-platform HM check.
{
  config,
  inputs,
  lib,
  self,
  ...
}:
{
  perSystem =
    {
      pkgs,
      system,
      ...
    }:
    let
      darwinEvals = lib.optionalAttrs (system == "aarch64-darwin") (
        lib.mapAttrs' (name: cfg: {
          name = "eval-${name}";
          value = pkgs.writeText "eval-${name}" (
            builtins.unsafeDiscardStringContext cfg.config.system.build.toplevel.drvPath
          );
        }) self.darwinConfigurations
      );

      linuxHome = config.flake.lib.mkHomeConfig {
        username = "aliaxy";
        hostname = "linux";
        system = "x86_64-linux";
        modules = [
          config.flake.modules.homeManager.linux-dev
        ]
        ++ lib.optionals (system != "x86_64-linux") [
          # catppuccin/nix evaluates some ports (e.g. starship) via IFD; use
          # the evaluator host's native arch-independent theme packages so
          # cross-platform checks work on Darwin without a Linux builder.
          {
            catppuccin.sources = inputs.catppuccin.packages.${system};
          }
        ];
      };

      linuxHomeEval =
        lib.optionalAttrs
          (builtins.elem system [
            "aarch64-darwin"
            "x86_64-linux"
          ])
          {
            eval-linux-home = pkgs.writeText "eval-linux-home" (
              builtins.unsafeDiscardStringContext linuxHome.activationPackage.drvPath
            );
          };
    in
    {
      checks = darwinEvals // linuxHomeEval;
    };
}
