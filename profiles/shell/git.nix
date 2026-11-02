{ ... }:
{
  hm.programs.git = {
    enable = true;
    signing = {
      key = "FCD98E04F6DA3009";
      signByDefault = true;
    };
    settings = {
      user.name = "Dageus";
      user.email = "jomouzio@gmail.com";
      format.signoff = true;
      merge.conflictstyle = "zdiff3";
      init.defaultBranch = "main";
      pull.ff = true;
      pull.rebase = true;
      rebase.autosquash = true;
      help.autoCorrect = "prompt";
      color.ui = "auto";
      gpg.format = "openpgp";

      alias = {
        todo = "branch --edit-description";

        next = "!f() { branch=$(git symbolic-ref --short -q HEAD); [ -z \"$branch\" ] && exit 1; c=$(git config \"branch.\${branch}.description\"); if [ -n \"$c\" ]; then printf '%s\\n' \"$c\" | bat -l md --file-name \"branch: \${branch}\"; else echo \"No description set for '\${branch}'.\" >&2; fi; }; f";
      };
    };
  };

  hm.programs.gh = {
    enable = true;
    settings.git_protocol = "ssh";
  };

  hm.programs.lazygit = {
    enable = true;
    settings = { };
  };

  hm.programs.delta = {
    enable = true;
    enableGitIntegration = true;

    options = {
      navigate = true; # n/N to jump between diff sections
      line-numbers = true;
      side-by-side = true;
      syntax-theme = "gruvbox-dark";
    };
  };
}
