{
  lib,
  pkgs,
  inputs,
  ...
}:
let
  mkPlugin =
    attrs:
    let
      plugin = pkgs.tmuxPlugins.mkTmuxPlugin attrs;
    in
    if (lib.hasAttr "extraConfig" attrs) then
      {
        inherit plugin;
        inherit (attrs) extraConfig;
      }
    else
      plugin;

  extraPlugins = map mkPlugin [
    {
      pluginName = "tmux-which-key";
      version = inputs.tmux-which-key.shortRev;
      src = inputs.tmux-which-key;
      rtpFilePath = "plugin.sh.tmux";
      extraConfig = ''
        set -g @tmux-which-key-xdg-enable 1;
      '';
    }
  ];
in
{
  hm.programs.tmux.plugins =
    with pkgs.tmuxPlugins;
    [
      gruvbox

      # Keyboard-driven text grabbing: prefix + F labels paths, SHAs, URLs,
      # IPs, UUIDs, git status/diff paths... in the pane; typing a label
      # copies it (tmux buffer + Wayland clipboard via wl-copy). prefix + J
      # instead jumps copy-mode's cursor to the match, to select freely from
      # there. Replaces tmux-thumbs (unmaintained since 2022, and its
      # prefix + Space was shadowed by tmux-which-key's menu).
      {
        plugin = fingers;
        extraConfig = ''
          # fingers rejects hex (#rrggbb) and then binds nothing, so these are
          # gruvbox's 256-colour indices (tmux-gruvbox dark256 uses the same):
          # 208 orange, 214 yellow, 109 blue, 241 bg3 grey.
          set -g @fingers-hint-style 'fg=colour208,bold'
          set -g @fingers-highlight-style 'fg=colour214'
          set -g @fingers-backdrop-style 'fg=colour241'
          set -g @fingers-selected-hint-style 'fg=colour109,bold'
          set -g @fingers-selected-highlight-style 'fg=colour109'
          set -g @fingers-show-copied-notification 1
        '';
      }

      sensible
      yank
      copycat
      open
      vim-tmux-navigator

      {
        plugin = resurrect;
        extraConfig = ''
          set -g @resurrect-strategy-vim 'session'
          set -g @resurrect-strategy-nvim 'session'
        '';
      }

      continuum
    ]
    ++ extraPlugins;

  hm.xdg.configFile = {
    "tmux/plugins/tmux-which-key/config.yaml".source = pkgs.writers.writeYAML "tmux-which-key-config" {
      command_alias_start_index = 200;
    };
  };
}
