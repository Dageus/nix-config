{ inputs, pkgs, ... }:
let
  yaml = pkgs.formats.yaml { };
in
{
  hm.home.packages = [
    inputs.workmux.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];

  hm.programs.zsh.shellAliases.wm = "workmux";

  hm.xdg.configFile."workmux/config.yaml".source = yaml.generate "workmux-config.yaml" {
    nerdfont = true;
    merge_strategy = "rebase";
    agent = "claude";
    worktree_dir = "~/.workmux/{project}";
    post_create = [ "if [ -f .envrc ]; then command -v direnv >/dev/null && direnv allow; fi" ];
    panes = [
      {
        command = "<agent>"; # placeholder workmux expands to the agent above
        focus = true;
      }
      { split = "horizontal"; } # plain shell next to the agent
    ];
  };

  hm.programs.tmux.extraConfig = ''
    # prefix + A: new worktree + agent window for a branch, in this session.
    bind-key A command-prompt -p "workmux add (branch):" \
      "run-shell -b 'cd \"#{pane_current_path}\" && workmux add --parent-session \"#{session_name}\" \"%%\"'"

    # prefix + W: dashboard of every agent across worktrees
    bind-key W display-popup -E -w 90% -h 80% -d "#{pane_current_path}" "workmux dashboard"

    # prefix + B: toggle the live agent-status sidebar
    bind-key B run-shell -b "workmux sidebar"
  '';
}
