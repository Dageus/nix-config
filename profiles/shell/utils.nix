{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    # Monitoring
    btop
    htop
    ncdu

    # Files & text
    tree
    wget
    fd
    ripgrep
    fzf
    bat
    eza
    jq
    file

    # System inspection
    pciutils # lspci
    usbutils # lsusb
    psmisc # killall, fuser
    lsof
    dnsutils # dig

    # Archives
    zip
    p7zip
    unrar

    # Wayland clipboard for the terminal (wl-copy / wl-paste)
    wl-clipboard

    # Secrets
    age
    sops
    mkpasswd
  ];
}
