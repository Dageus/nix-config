{ ... }:
{
  services.tailscale = {
    enable = true;
    openFirewall = true; # UDP 41641
    useRoutingFeatures = "client";
    extraUpFlags = [ "--ssh" ];
  };
}
