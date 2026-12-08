# Delta-only per-language overrides for Zed.
# language_servers merge semantics:
#   "..."   expands the remaining default servers here
#   "!name" disables a server
#   a list without "..." replaces the default set entirely
{
  C = {
    language_servers = [
      "!sourcekit-lsp"
      "..."
    ];
    use_on_type_format = false;
    prettier.allowed = false;
    debuggers = [ "CodeLLDB" ];
  };

  "C++" = {
    language_servers = [
      "!sourcekit-lsp"
      "..."
    ];
    use_on_type_format = false;
    prettier.allowed = false;
    debuggers = [ "CodeLLDB" ];
  };

  CSS = {
    language_servers = [
      "tailwindcss-intellisense-css"
      "!vscode-css-language-server"
      "!tailwindcss-language-server"
      "biome"
      "..."
    ];
    formatter.language_server.name = "biome";
    prettier.allowed = false;
  };

  Dart = {
    code_actions_on_format = {
      "source.organizeImports" = true;
      "source.fixAll" = true;
    };
    debuggers = [ "Dart" ];
  };

  Dockerfile = {
    language_servers = [
      "docker-language-server"
      "dockerfile-language-server"
      "..."
    ];
    debuggers = [ "buildx-dockerfile" ];
  };

  Fish = {
    formatter.external.command = "fish_indent";
  };

  "Git Commit" = {
    allow_rewrap = "anywhere";
    soft_wrap = "editor_width";
    preferred_line_length = 72;
  };

  Go = {
    hard_tabs = true;
    code_actions_on_format."source.organizeImports" = true;
    language_servers = [
      "gopls"
      "golangci-lint"
    ];
    debuggers = [ "Delve" ];
  };

  Java = {
    tab_size = 4;
    code_actions_on_format."source.organizeImports" = true;
    prettier.allowed = false;
    debuggers = [ "Java" ];
  };

  JavaScript = {
    language_servers = [
      "typescript-ls"
      "!vtsls"
      "!typescript-language-server"
      "!eslint"
      "biome"
      "..."
    ];
    formatter.language_server.name = "biome";
    code_actions_on_format = {
      "source.fixAll.biome" = true;
      "source.organizeImports.biome" = true;
    };
    prettier.allowed = false;
  };

  JSON = {
    language_servers = [
      "biome"
      "..."
    ];
    formatter.language_server.name = "biome";
    prettier.allowed = false;
  };

  JSONC = {
    language_servers = [
      "biome"
      "..."
    ];
    formatter.language_server.name = "biome";
    prettier.allowed = false;
  };

  JSX = {
    language_servers = [
      "typescript-ls"
      "!vtsls"
      "!typescript-language-server"
      "!eslint"
      "biome"
      "..."
    ];
    formatter.language_server.name = "biome";
    code_actions_on_format = {
      "source.fixAll.biome" = true;
      "source.organizeImports.biome" = true;
    };
    prettier.allowed = false;
  };

  Kotlin = {
    language_servers = [
      "!kotlin-language-server"
      "kotlin-lsp"
      "..."
    ];
  };

  Markdown = {
    language_servers = [
      "rumdl"
      "!biome"
      "..."
    ];
    use_on_type_format = false;
    remove_trailing_whitespace_on_save = false;
    allow_rewrap = "anywhere";
    soft_wrap = "editor_width";
    completions.words = "disabled";
    formatter.language_server.name = "rumdl";
    prettier.allowed = false;
  };

  Nginx = {
    formatter.external = {
      command = "nginxfmt";
      arguments = [ "-" ];
    };
  };

  Nix = {
    language_servers = [
      "!nil"
      "..."
    ];
    formatter.external = {
      command = "nixfmt";
      arguments = [
        "--filename"
        "{buffer_path}"
      ];
    };
  };

  Proto = {
    language_servers = [
      "buf"
      "!protols"
      "!protobuf-language-server"
      "..."
    ];
  };

  Python = {
    tab_size = 4;
    code_actions_on_format = {
      "source.fixAll.ruff" = true;
      "source.organizeImports.ruff" = true;
    };
    formatter.language_server.name = "ruff";
    debuggers = [ "Debugpy" ];
    language_servers = [
      "!basedpyright"
      "!pyright"
      "!pylsp"
      "!pyrefly"
      "ruff"
      "ty"
      "..."
    ];
  };

  "Rainbow TSV (⭲)" = {
    remove_trailing_whitespace_on_save = false;
    show_whitespaces = "all";
  };

  Ruby = {
    language_servers = [
      "!solargraph"
      "ruby-lsp"
      "!rubocop"
      "!sorbet"
      "!steep"
      "!kanayago"
      "!fuzzy-ruby-server"
      "..."
    ];
  };

  Rust = {
    tab_size = 4;
    debuggers = [ "CodeLLDB" ];
  };

  "Shell Script" = {
    formatter.external = {
      command = "shfmt";
      arguments = [
        "--filename"
        "{buffer_path}"
        "-i"
        "2"
        "-ci"
      ];
    };
  };

  SQL = {
    tab_size = 4;
    formatter.external = {
      command = "sqruff";
      arguments = [
        "fix"
        "-"
      ];
    };
  };

  Swift = {
    language_servers = [
      "sourcekit-lsp"
      "package-swift-lsp"
      "..."
    ];
    formatter.external = {
      command = "swiftformat";
      arguments = [
        "--stdinpath"
        "{buffer_path}"
        "--indent"
        "2"
      ];
    };
    debuggers = [ "Swift" ];
  };

  TOML = {
    language_servers = [
      "!taplo"
      "tombi"
      "..."
    ];
    formatter.language_server.name = "tombi";
    prettier.allowed = false;
  };

  TSX = {
    language_servers = [
      "typescript-ls"
      "!vtsls"
      "!typescript-language-server"
      "!eslint"
      "biome"
      "..."
    ];
    formatter.language_server.name = "biome";
    code_actions_on_format = {
      "source.fixAll.biome" = true;
      "source.organizeImports.biome" = true;
    };
    prettier.allowed = false;
  };

  TypeScript = {
    language_servers = [
      "typescript-ls"
      "!vtsls"
      "!typescript-language-server"
      "!eslint"
      "biome"
      "..."
    ];
    formatter.language_server.name = "biome";
    code_actions_on_format = {
      "source.fixAll.biome" = true;
      "source.organizeImports.biome" = true;
    };
    prettier.allowed = false;
  };

  "Vue.js" = {
    language_servers = [
      "vue-language-server"
      "vtsls"
      "!typescript-ls"
      "!typescript-language-server"
      "!eslint"
      "!biome"
      "..."
    ];
    prettier.allowed = true;
  };

  YAML = {
    language_servers = [
      "!docker-compose"
      "!biome"
      "..."
    ];
    prettier.allowed = false;
    formatter.external = {
      command = "yamlfmt";
      arguments = [ "-in" ];
    };
  };
}
