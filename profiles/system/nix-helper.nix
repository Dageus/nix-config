{ config, ... }:
{
  programs.nh = {
    enable = true;

    clean = {
      enable = true;
      dates = "weekly";
      extraArgs = "--keep-since 5d --keep 5";
    };

    flake = "/home/${config.my.user.name}/nix-config";
  };
}
