{ config, pkgs, ... }:
let
  toml = pkgs.formats.toml { };
  umbriel = config.programs.umbriel.package;
in
{
  # Adds the "Umbriel" session to the display manager and its screencast portal
  programs.umbriel.enable = true;

  # Start from umbriel's shipped config (layout, effects, noctalia layer rules,
  # media keys routed through noctalia) and only override on top of it: the
  # including file applies last, and [keybinds] merges by key.
  hm.xdg.configFile."umbriel/config.toml".source = toml.generate "umbriel-config.toml" {
    include.files = [ "${umbriel}/share/umbriel/config.toml" ];
    # Wallpaper colors from noctalia's "umbriel" theme template (noctalia.nix).
    # Listing it here also stops the template's apply.sh from trying to add it
    # to this read-only file itself.
    include.optional.files = [ "noctalia.toml" ];

    general.autostart = [
      "noctalia"
      # Polkit auth agent, umbriel ships none (same as niri)
      "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
    ];

    # Same muscle memory as niri.nix where the defaults differ
    keybinds = {
      "Mod+Space" = "spawn:vicinae toggle"; # default: scratchpad-toggle
      "Mod+Grave" = "scratchpad-toggle";
      "Mod+V" = {
        action = "window-toggle-floating";
        repeat = false;
      };
      "Mod+T" = {
        # default: window-toggle-floating (moved to Mod+V above)
        action = "spawn:kitty sesh picker";
        repeat = false;
      };
      "Mod+B" = "spawn:firefox";
      "Mod+E" = "spawn:kitty zsh -i -c yazi";
      "Mod+Alt+L" = "spawn:noctalia msg session lock";
    };
  };
}
