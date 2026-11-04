{ ... }:
{
  hm.programs.fzf = {
    enable = true;
    tmux.enableShellIntegration = true;
  };

  hm.programs.sesh = {
    enable = true;
    enableTmuxIntegration = true; # binds (prefix + s) to a fuzzy session/project picker
    icons = true;

    settings = {
      window = [
        { name = "shell"; }
        {
          name = "agent";
          startup_script = "claude";
        }
        {
          name = "rust";
          path = "~/projects/leet/rust";
          startup_script = "nvim";
        }
        {
          name = "go";
          path = "~/projects/leet/go";
          startup_script = "nvim";
        }

        # thesis: windows are looked up by *name*, so each directory needs its
        # own named window (three "nvim" entries would all be the same one).
        # `path` is absolute/~, not relative to the session's path.
        {
          name = "drift";
          path = "~/thesis/DRIFT";
          startup_script = "nvim";
        }
      ];

      session = [
        {
          name = "nix-config";
          path = "~/nix-config";
          startup_command = "nvim";
          windows = [
            "shell"
            "agent"
          ];
        }
        {
          name = "blog";
          path = "~/projects/blog";
          startup_command = "nvim";
          windows = [
            "shell"
            "agent"
          ];
        }
        {
          name = "issue_scout";
          path = "~/projects/issue_scout";
          startup_command = "nvim";
          windows = [
            "shell"
            "agent"
          ];
        }
        {
          name = "leet";
          path = "~/projects/leet";
          windows = [
            "rust"
            "go"
          ];
        }
        {
          name = "car-scraper";
          path = "~/projects/car-comparator";
          startup_command = "nvim";
          windows = [
            "shell"
            "agent"
          ];
        }
        {
          name = "microchat";
          path = "~/projects/MicroChat";
          startup_command = "nvim";
          windows = [
            "shell"
            "agent"
          ];
        }
        {
          name = "proxmox";
          path = "~/projects/proxmox_automation";
          startup_command = "nvim";
          windows = [
            "shell"
            "agent"
          ];
        }
        {
          name = "thesis";
          path = "~/thesis/DRIFT";
          windows = [
            "drift"
            "shell"
            "agent"
          ];
        }
      ];
    };
  };
}
