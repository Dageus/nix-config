{ pkgs, ... }:
{
  # herdr: terminal multiplexer built around coding agents (detects Claude Code,
  # Codex, ... from the foreground process). Default prefix is C-b, so it doesn't
  # clash with tmux's C-Space.
  hm.home.packages = [ pkgs.herdr ];
}
