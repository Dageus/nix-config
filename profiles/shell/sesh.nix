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
        }
        {
          name = "go";
          path = "~/projects/leet/go";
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
          name = "leet";
          path = "~/projects/leet";
          startup_command = "nvim";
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
      ];
    };
  };
}
