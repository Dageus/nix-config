{ ... }:
{
  services.openssh = {
    enable = true;
    openFirewall = false;

    settings = {
      # Security best practices
      PasswordAuthentication = false;
      PermitRootLogin = "no";
    };
  };
}
