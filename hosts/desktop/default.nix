{
  inputs,
  profiles,
  pkgs,
  ...
}:
{
  my = {
    user.name = "jomouzio";
    user.fullName = "Jomouzio";

    system.hostName = "desktop";
    system.type = "laptop";
    system.isGaming = true;

    hardware.cpu.vendor = "intel";
    hardware.nvidia = {
      enable = true;
      busIds = {
        type = "intel";
        igpu = "PCI:0:2:0";
        nvidia = "PCI:1:0:0";
      };
    };

    system.wallpaper = ../../config/wallpapers/Sekiro.png;
    system.profile = ../../config/profile/kisuke_urahara.jpg;

    power.backend = "power-profiles-daemon";

    secrets.sops.enable = true;
    theme.enable = true;
  };

  imports = with profiles; [
    inputs.hardware.nixosModules.common-cpu-intel
    inputs.hardware.nixosModules.common-pc-laptop-ssd
    "${inputs.hardware}/common/cpu/intel/kaby-lake"
    ./hardware-configuration.nix
    ./disks.nix
    ./home.nix

    games.core
    games.steam
    games.launchers
    games.emulators

    laptop.sleep
    laptop.thermald

    hardware.bluetooth
    hardware.disks
    hardware.zram

    editors.nvim

    system.boot.grub

    system.nix-ld
    system.nix-helper
    system.audio
    system.locales
    system.swappiness

    services.ssh

    graphical.xdg
    graphical.file-explorer.thunar
    graphical.desktops.niri
    graphical.desktops.umbriel
    graphical.noctalia
    graphical.udiskie
    graphical.vicinae
    graphical.kitty
    graphical.firefox
    graphical.spotify
    graphical.discord
    graphical.mpv
    graphical.obs
    graphical.obsidian

    music.reaper

    greeter.sddm

    security.gpg

    shell.direnv
    shell.fastfetch
    shell.git
    shell.network-tools
    shell.nix-index
    shell.multiplexers.sesh
    shell.multiplexers.tmux
    shell.utils
    shell.multiplexers.workmux
    shell.multiplexers.herdr
    shell.multiplexers.rex
    shell.yazi
    shell.zoxide
    shell.zsh

    virtualization.docker

    networking.tailscale
    networking.trust-tailnet
    networking.networkmanager
  ];

  fonts.packages = with pkgs; [
    nerd-fonts.iosevka
  ];

  hm.home.packages = with pkgs; [
    arandr
    ani-cli
    stremio-linux-shell
    claude-code
  ];

  boot.initrd.availableKernelModules = [
    "usb_storage"
    "sd_mod"
  ];

  # DO NOT CHANGE: https://wiki.nixos.org/wiki/FAQ/When_do_I_update_stateVersion
  system.stateVersion = "23.11";
}
