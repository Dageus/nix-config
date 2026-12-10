{ pkgs, ... }:
let
  reaper =
    (pkgs.reaper.override {
      jackLibrary = pkgs.pipewire.jack;
    }).overrideAttrs
      (old: {
        postInstall = (old.postInstall or "") + ''
          wrapProgram $out/opt/REAPER/reaper \
            --set-default PIPEWIRE_LATENCY 128/48000
        '';
      });
in
{
  hm.home.packages = [ reaper ];

  hm.home.file = {
    ".vst3/surge-xt".source = "${pkgs.surge-xt}/lib/vst3";
    ".vst3/sfizz".source = "${pkgs.sfizz-ui}/lib/vst3";
  };
}
