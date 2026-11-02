{ pkgs, ... }:
{
  hm.home.packages = with pkgs; [
    pcsx2
  ];

  # Run PCSX2 under gamemode (it has no built-in gamemode support), and on the
  # NVIDIA dGPU via PRIME render offload instead of the Intel iGPU that drives
  # the display by default in this offload setup.
  hm.xdg.desktopEntries.PCSX2 = {
    name = "PCSX2";
    genericName = "PlayStation 2 Emulator";
    comment = "Sony PlayStation 2 emulator";
    icon = "PCSX2";
    exec = "gamemoderun nvidia-offload pcsx2-qt";
    terminal = false;
    categories = [
      "Game"
      "Emulator"
    ];
  };
}
