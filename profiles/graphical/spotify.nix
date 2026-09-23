{
  inputs,
  lib,
  pkgs,
  ...
}:
{
  home-manager.sharedModules = [
    inputs.spicetify-nix.homeManagerModules.default
  ];

  networking.firewall.allowedUDPPorts = [ 5353 ]; # mDNS for Google Cast

  # Spotify's zygote fork fails under niri's native Wayland GPU init
  # (FATAL: GPU process isn't usable). --no-zygote avoids the crash;
  # Chromium then falls back to XWayland with GPU compositing intact.
  hm.xdg.desktopEntries.spotify = {
    name = "Spotify";
    genericName = "Music Player";
    icon = "spotify-client";
    exec = "spotify --no-zygote --ozone-platform=x11 %U";
    terminal = false;
    categories = [
      "Audio"
      "Music"
      "Player"
      "AudioVideo"
    ];
    mimeType = [ "x-scheme-handler/spotify" ];
  };

  hm.programs.spicetify =
    let
      spicePkgs = inputs.spicetify-nix.legacyPackages.${pkgs.stdenv.hostPlatform.system};
    in
    {
      enable = true;
      spotifyPackage = pkgs.spotify;

      theme = lib.mkForce spicePkgs.themes.sleek;
      colorScheme = lib.mkForce "BladeRunner";

      enabledExtensions = with spicePkgs.extensions; [
        fullAppDisplay
        autoSkipVideo
        shuffle
        hidePodcasts
      ];

      enabledSnippets = with spicePkgs.snippets; [
        rotatingCoverart
        pointer
      ];

      enabledCustomApps = with spicePkgs.apps; [
        lyricsPlus
        ncsVisualizer
      ];
    };
}
