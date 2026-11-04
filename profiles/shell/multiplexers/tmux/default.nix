{ lib, pkgs, ... }:
let
  inherit (lib) getExe;
in
{
  imports = [ ./plugins.nix ];

  # Unmap kitty's default previous/next-tab shortcuts
  hm.programs.kitty.extraConfig = ''
    map ctrl+shift+left
    map ctrl+shift+right
  '';

  hm.stylix.targets.tmux.enable = false;
  hm.programs.tmux = {
    enable = true;

    prefix = "C-Space";
    baseIndex = 1;
    escapeTime = 0;
    mouse = true;
    clock24 = true;
    keyMode = "vi";
    historyLimit = 10000;

    shell = getExe pkgs.zsh;
    terminal = "tmux-256color";

    extraConfig = ''
      set-option -as terminal-features ",*:RGB"
      set-option -as terminal-overrides ",*:Tc"
      set-option -g focus-events on
      set-option -g status-position bottom

      set -g detach-on-destroy off
      set -g renumber-windows on

      set-option -sa terminal-overrides ',xterm-256color:RGB'
      set -as terminal-overrides ',*:Smulx=\E[4::%p1%dm'
      set -as terminal-overrides ',*:Setulc=\E[58::2::%p1%{65536}%/%d::%p1%{256}%/%{255}%&%d::%p1%{255}%&%d%;m'

      bind c new-window -c "#{pane_current_path}"

      # Reorder windows with Ctrl+Shift+Left/Right
      bind-key -n C-S-Left swap-window -d -t -1
      bind-key -n C-S-Right swap-window -d -t +1

      set -g pane-border-style 'fg=#504945'
      set -g pane-active-border-style 'fg=#fe8019'
      set -g window-style 'fg=#928374'
      # `terminal`, not `default`: in tmux styles `default` means "inherit",
      # which made the active pane inherit window-style's grey too.
      set -g window-active-style 'fg=terminal'

      set -g @tmux-gruvbox 'dark256'
    '';
  };
}
