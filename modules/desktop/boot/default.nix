{ lib, ... }: {

  imports = [
    ./grub.nix
    ./systemd.nix
    ./lanzaboote.nix
  ];

  options.my.desktop.boot = {
    type = lib.mkOption {
      type = lib.types.enum [
        "grub"
        "systemd"
        "lanzaboote"
        "none"
      ];
      default = "none";
      description = "Desktop Environment/Window Manager implementation to enable.";
    };
  };
}
