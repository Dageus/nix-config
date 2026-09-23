{
  inputs,
  profiles,
  pkgs,
  ...
}:
{
  # === Configuration of host ==================================================

  my = {
    user.name = "jomouzio";
    user.fullName = "Jomouzio";
    system.hostName = "desktop";

    system.type = "laptop";
    system.isGaming = true;
    system.wallpaper = ../../config/wallpapers/Sekiro.png;
    system.profile = ../../config/profile/kisuke_urahara.jpg;

    hardware.nvidia = {
      enable = true;
      busIds = {
        type = "intel";
        igpu = "PCI:0:2:0";
        nvidia = "PCI:1:0:0";
      };
    };

    hardware.cpu.vendor = "intel";

    power.backend = "power-profiles-daemon";

    # DE/WM definition is now a module, not a toggle profile
    # desktop.environment.type = "niri";

    # my.desktop.greeter = {
    # type = "sddm";
    # theme = "silentSDDM";
    # image = config.my.system.wallpaper;
    # };

    # my.desktop.boot = {
    # type = "grub";
    # theme = "yorha";
    # };

    secrets.sops = {
      enable = true;
    };

    # theme
    theme = {
      enable = true;
    };
  };

  # === Features of host =======================================================

  services.power-profiles-daemon.enable = true;

  imports = with profiles; [
    inputs.hardware.nixosModules.common-cpu-intel
    inputs.hardware.nixosModules.common-pc-laptop-ssd
    "${inputs.hardware}/common/cpu/intel/kaby-lake"
    ./hardware-configuration.nix
    ./disks.nix
    ./home.nix

    # Profiles =================================================================

    laptop.sleep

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

    games.core
    games.steam
    games.launchers
    games.emulators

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
    shell.tmux
    shell.utils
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
