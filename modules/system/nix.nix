# Common Nix daemon settings shared across Darwin and future NixOS hosts.
_:
let
  sharedNix = { username, ... }: {
    nix.settings = {
      experimental-features = "nix-command flakes";
      extra-trusted-users = [
        username
      ];
      extra-substituters = [
        "https://devenv.cachix.org"
        "https://nixpkgs-python.cachix.org"
      ];
      extra-trusted-public-keys = [
        "devenv.cachix.org-1:w1cLUi8dv3hnoSPGAuibQv+f9TZLr6cv/Hm9XgU50cw="
        "nixpkgs-python.cachix.org-1:hxjI7pFxTyuTHn2NkvWCrAUcNZLNS3ZAvfYNuYifcEU="
      ];
    };

    nixpkgs.config.allowUnfree = true;
  };
in
{
  flake.modules.darwin.system-nix = sharedNix;
  flake.modules.nixos.system-nix = sharedNix;
}
