{ pkgs, ... }:
{
  imports = [ ./nixvim.nix ];

  # ripgrep is a hard dependency of mini.pick's live grep. The formatters are
  # editor-level tools (used regardless of which project you're in), so they
  # live here rather than in a per-project flake devShell.
  hm.home.packages = with pkgs; [
    ripgrep
    stylua
    nixfmt
    prettier
    ruff
  ];

  hm.home.sessionVariables = {
    EDITOR = "nvim";
    VISUAL = "nvim";
  };
}
