# Passive AI agent skills configuration.
# Distributes shared skills from `_skills/` (ignored by import-tree) to enabled
# coding agents (Antigravity, Claude Code, Codex) and `~/.agents/skills/`.
_: {
  flake.modules.homeManager.config-agents =
    {
      config,
      lib,
      ...
    }:
    let
      skills = {
        devenv = ./_skills/devenv;
      };

      anyAgentEnabled =
        config.programs.antigravity-cli.enable
        || config.programs.claude-code.enable
        || config.programs.codex.enable;

      mkSkillLinks =
        prefix:
        lib.mapAttrs' (
          name: source:
          lib.nameValuePair "${prefix}/${name}" {
            inherit source;
          }
        ) skills;
    in
    {
      programs.antigravity-cli.skills = skills;
      programs.claude-code.skills = skills;
      programs.codex.skills = skills;

      home.file = lib.mkIf anyAgentEnabled (mkSkillLinks ".agents/skills");
    };
}
