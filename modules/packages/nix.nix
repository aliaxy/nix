# Channel 1: OS-level Nix packages, system services, fonts, and shell registration.
_: {
  flake.modules.darwin.packages-nix =
    {
      config,
      lib,
      pkgs,
      ...
    }:
    {
      options.my.darwin.fonts.mapleMono = lib.mkOption {
        type = lib.types.package;
        default = pkgs.maple-mono.NF-CN-unhinted;
        defaultText = lib.literalExpression "pkgs.maple-mono.NF-CN-unhinted";
        description = ''
          Maple Mono font package to install. Defaults to the unhinted variant for
          Retina/HiDPI displays; override with a hinted variant (e.g.
          `pkgs.maple-mono.NF-CN`) on 1K / low-DPI displays.
        '';
      };

      config = {
        # System services
        services.tailscale.enable = true;

        # System fonts (keep JetBrainsMono Nerd Font as backup)
        fonts.packages = [
          config.my.darwin.fonts.mapleMono
          pkgs.nerd-fonts.jetbrains-mono
        ];

        # OS-level utilities (mas is required by homebrew.masApps)
        environment.systemPackages = [
          pkgs.mas
        ];

        # Register fish in /etc/shells
        programs.fish.enable = true;
        environment.shells = [ pkgs.fish ];
      };
    };

  flake.modules.nixos.packages-nix = { pkgs, ... }: {
    services.tailscale.enable = true;

    fonts.packages = [
      pkgs.maple-mono.NF-CN
      pkgs.nerd-fonts.jetbrains-mono
    ];

    programs.fish.enable = true;
  };
}
