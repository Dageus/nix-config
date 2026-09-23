{ ... }:
{
  # Requires services.udisks2 (profiles/hardware/disks.nix) — the daemon
  # this actually talks to over DBus.
  hm.services.udiskie = {
    enable = true;
    tray = "auto"; # only show the tray icon when a device is actually present
    notify = true;
    automount = true;
  };

  # SNI/AppIndicator protocol, so udiskie's tray icon shows up in noctalia's
  # (or any Wayland) tray widget rather than needing an X11 tray.
  hm.xsession.preferStatusNotifierItems = true;
}
