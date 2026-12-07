# Passive Fish shell configuration: interactive init, aliases, functions, plugins.
_: {
  flake.modules.homeManager.config-fish =
    {
      hostname,
      lib,
      pkgs,
      ...
    }:
    {
      programs.fish = {
        interactiveShellInit = ''
          set fish_greeting # suppress the default greeting

          # fix starship prompt to only have newlines after the first command
          # https://github.com/starship/starship/issues/560#issuecomment-2409922650
          function prompt_newline --on-event fish_postexec
          end

          function starship_transient_prompt_func
            tput cuu1
            starship module character
          end
        '';

        shellAliases = {
          ls = "eza";
          la = "ls -a";
          ll = "ls -lh";
          lla = "ll -a";
          lg = "lla --git";
          tree = "ls -T";
          rmi = "rm -i";
          cat = "bat";
          jy = "fastfetch";
          ngc = "nix-collect-garbage -d";
          nfu = "nix flake update";
          nfl = "nix flake lock";
          nfc = "nix flake check";
          da = "direnv allow";
        };

        functions = {
          mkdev = {
            description = "Init a Prelude dev shell template (github:Sonatelle/prelude)";
            body = ''
              set -l tmpl default
              if test (count $argv) -gt 0
                  set tmpl $argv[1]
              end
              # Templates ship their own .envrc; run `direnv allow` after init.
              nix flake init -t github:Sonatelle/prelude#$tmpl
            '';
          };
        }
        // lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
          drb = {
            description = "Rebuild and switch the ${hostname} nix-darwin configuration";
            body = "sudo darwin-rebuild switch --flake ~/nix#${hostname}";
          };
        };

        plugins = [
          {
            name = "fish-completion-sync";
            src = pkgs.fetchFromGitHub {
              owner = "iynaix";
              repo = "fish-completion-sync";
              rev = "4f058ad2986727a5f510e757bc82cbbfca4596f0";
              hash = "sha256-kHpdCQdYcpvi9EFM/uZXv93mZqlk1zCi2DRhWaDyK5g=";
            };
          }
        ];
      };
    };
}
