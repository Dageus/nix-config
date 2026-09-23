{ pkgs, ... }:
{
  hm.home.packages = with pkgs; [
    pcsx2
  ];

  # Run PCSX2 on the NVIDIA dGPU via PRIME render offload, instead of the
  # Intel iGPU that drives the display by default in this offload setup.
  hm.xdg.desktopEntries.PCSX2 = {
    name = "PCSX2";
    genericName = "PlayStation 2 Emulator";
    comment = "Sony PlayStation 2 emulator";
    icon = "PCSX2";
    exec = "nvidia-offload pcsx2-qt";
    terminal = false;
    categories = [
      "Game"
      "Emulator"
    ];
  };
}
