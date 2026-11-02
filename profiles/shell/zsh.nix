{ lib, ... }:
{
  hm.programs.bash.enable = true;

  programs.zsh.enable = true;

  # Enable zsh shell
  hm.programs.zsh = {
    enable = true;
    enableCompletion = true;

    autocd = true;

    shellAliases = {
      ll = "ls -l";
      update = "sudo nixos-rebuild switch --flake ~/nix-config#$HOST";
      # update = "nh os switch";
    };

    # Oh-My-Zsh
    oh-my-zsh = {
      enable = true;
      plugins = [
        "git"
        "sudo"
      ];
      theme = "robbyrussell";
    };

    autosuggestion.enable = true;
    syntaxHighlighting.enable = true;

    initContent = lib.mkOrder 1200 ''
      _last_git_branch=""

        _print_git_branch_todo() {
          # Fail fast if not in a git repo
          command git rev-parse --is-inside-work-tree >/dev/null 2>&1 || { _last_git_branch=""; return; }

          local branch
          branch=$(command git symbolic-ref --short -q HEAD 2>/dev/null)

          # Don't run on detached HEAD or if we are still on the same branch
          [[ -z "$branch" || "$branch" == "$_last_git_branch" ]] && return
          _last_git_branch="$branch"

          local desc
          desc=$(command git config "branch.''${branch}.description" 2>/dev/null)
          [[ -n "$desc" ]] && printf "\n\033[1;33m[NEXT UP: %s]\033[0m\n%s\n\n" "$branch" "$desc"
        }

        autoload -Uz add-zsh-hook
        add-zsh-hook chpwd _print_git_branch_todo
    '';
  };

  hm.home.sessionVariables = {
    GOPATH = "$HOME/go";
  };
}
