{
  config,
  pkgs,
  ...
}:
{
  environment.systemPackages = with pkgs; [
    obs-studio
  ];

  boot.extraModulePackages = with config.boot.kernelPackages; [
    # FIXME: remove the override once fixed upstream. The kernel's modules_install
    # now runs depmod itself, leaving module index files (modules.alias, ...) in
    # $out that collide with the kernel's own when NixOS merges the modules
    (v4l2loopback.overrideAttrs (old: {
      postInstall = (old.postInstall or "") + ''
        rm -f $out/lib/modules/*/modules.*
      '';
    }))
  ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    options v4l2loopback devices=1 video_nr=1 card_label="OBS Cam" exclusive_caps=1
  '';
  security.polkit.enable = true;
}
