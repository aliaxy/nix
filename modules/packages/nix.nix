# Channel 1: OS-level Nix packages, system services, fonts, and shell registration.
_: {
  flake.modules.darwin.packages-nix = {pkgs, ...}: {
    # System services
    services.tailscale.enable = true;

    # System fonts
    fonts.packages = [
      pkgs.nerd-fonts.jetbrains-mono
    ];

    # OS-level utilities (mas is required by homebrew.masApps)
    environment.systemPackages = [
      pkgs.mas
    ];

    # Register fish in /etc/shells
    programs.fish.enable = true;
    environment.shells = [pkgs.fish];
  };

  flake.modules.nixos.packages-nix = {pkgs, ...}: {
    services.tailscale.enable = true;

    fonts.packages = [
      pkgs.nerd-fonts.jetbrains-mono
    ];

    programs.fish.enable = true;
  };
}
