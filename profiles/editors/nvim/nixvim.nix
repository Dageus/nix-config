{ inputs, ... }:
{
  # Pulls in nixvim's home-manager module. Self-contained here (same pattern
  # as spotify.nix/noctalia.nix) so this profile carries its own flake input.
  home-manager.sharedModules = [
    inputs.nixvim.homeModules.nixvim
  ];

  imports = [
    ./core
    ./plugins
  ];

  hm.programs.nixvim = {
    enable = true;
    defaultEditor = true;
    viAlias = true;
    vimAlias = true;
    vimdiffAlias = true;
    enablePrintInit = false;
    enableMan = false;

    nixpkgs.useGlobalPackages = true;

    globals = {
      mapleader = " ";
      maplocalleader = " ";
      have_nerd_font = true;
    };
  };
}
