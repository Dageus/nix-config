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

      tmux-thumbs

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
