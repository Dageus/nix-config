{ inputs, ... }:
{
  # Rex (Superlogical) is in closed beta: the only client is the macOS app, so on
  # Linux this is the `rex` CLI plus a personal server (systemd user service,
  # local Unix socket only) for the CLI and agents to drive.
  hm.imports = [ inputs.rex.homeManagerModules.default ];

  hm.programs.rex = {
    enable = true;
    # The guard only matters for ssh run inside a Rex terminal, and needs
    # hm's programs.ssh to own ~/.ssh/config; no Linux client yet, so skip it
    sshGuard = false;
  };

  hm.services.rex.enable = true;
}
