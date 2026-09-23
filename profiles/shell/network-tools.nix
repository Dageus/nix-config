{ pkgs, ... }:
{
  environment.systemPackages = with pkgs; [
    nmap # port scanning / host discovery
    whois
    traceroute
    mtr # combined traceroute + ping, live view
    tcpdump
    netcat # nc
  ];
}
