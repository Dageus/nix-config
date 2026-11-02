{ pkgs, ... }:
{
  hm.home.packages = with pkgs; [
    eden
  ];
}
