# China mirror configurations — standalone optional Home Manager module.
# Applied on domestic workstations; omitted on overseas hosts (e.g. VPS).
_: {
  flake.modules.homeManager.mirrors-cn = { lib, ... }: {
    # Go module proxy via goproxy.cn.
    home.sessionVariables = {
      GOPROXY = "https://goproxy.cn,direct";
    };

    # PyPI mirror via Tsinghua TUNA (appended after top-level keys in dev.nix).
    xdg.configFile."uv/uv.toml".text = lib.mkAfter ''
      [[index]]
      url = "https://mirrors.tuna.tsinghua.edu.cn/pypi/web/simple/"
      default = true
    '';

    # Cargo registry mirror via rsproxy.
    home.file.".cargo/config.toml".text = ''
      [source.crates-io]
      replace-with = 'rsproxy-sparse'
      [source.rsproxy]
      registry = "https://rsproxy.cn/crates.io-index"
      [source.rsproxy-sparse]
      registry = "sparse+https://rsproxy.cn/index/"
      [registries.rsproxy]
      index = "https://rsproxy.cn/crates.io-index"
      [net]
      git-fetch-with-cli = true
    '';
  };
}
