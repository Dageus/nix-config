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

    system.hostName = "laptop";
    system.type = "laptop";

    hardware.cpu.vendor = "intel";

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

    graphical.obsidian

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
    graphical.niri
    graphical.noctalia
    graphical.udiskie
    graphical.vicinae
    graphical.kitty
    graphical.firefox
    graphical.spotify
    graphical.discord
    graphical.mpv
    graphical.obs

    greeter.sddm

    security.gpg

    shell.direnv
    shell.fastfetch
    shell.git
    shell.network-tools
    shell.nix-index
    shell.sesh
    shell.tmux
    shell.utils
    shell.workmux
    shell.yazi
    shell.zoxide
    shell.zsh

    virtualization.docker

    services.syncthing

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
