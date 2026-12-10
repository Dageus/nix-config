{ ... }:
{
  hm.programs.fzf = {
    enable = true;
    tmux.enableShellIntegration = true;
  };

  hm.programs.sesh = {
    enable = true;
    enableTmuxIntegration = true;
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
          name = "nature_cloud";
          path = "~/projects/nature_cloud";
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
