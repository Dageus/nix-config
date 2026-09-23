{
  config,
  lib,
  pkgs,
  inputs,
  ...
}:
let
  inherit (lib) getExe;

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
        # Use XDG config file for which-key plugin
        set -g @tmux-which-key-xdg-enable 1;
      '';
    }
  ];
in
{
  hm.stylix.targets.tmux.enable = false;
  hm.programs.tmux = {
    enable = true;

    prefix = "C-Space";
    baseIndex = 1;
    escapeTime = 10;
    mouse = true;
    clock24 = true;
    keyMode = "vi";
    historyLimit = 10000;

    shell = getExe pkgs.zsh;
    terminal = "tmux-256color";

    plugins =
      with pkgs.tmuxPlugins;
      [
        # Themes should load before other plugins, so their content renders
        # correctly (per tmux-gruvbox's own docs).
        gruvbox

        sensible
        yank
        copycat
        open
        vim-tmux-navigator

        # Resurrect plugin with its specific config attached
        {
          plugin = resurrect;
          extraConfig = ''
            set -g @resurrect-strategy-vim 'session'
            set -g @resurrect-strategy-nvim 'session'
          '';
        }

        # Continuum must be defined AFTER resurrect
        continuum
      ]
      ++ extraPlugins;

    extraConfig = ''
      set-option -as terminal-features ",*:RGB"
      set-option -as terminal-overrides ",*:Tc"
      set-option -g focus-events on
      set-option -g status-position bottom

      # NOTE: tmux-gruvbox is a fixed theme (256-colour palette below), not
      # a stylix target, so it won't follow `my.theme.scheme` if that ever
      # changes off gruvbox. Its right-status sections (X/Y/Z) show
      # date/time/hostname by default — the kanagawa theme's richer status
      # (git/battery/network) isn't a like-for-like feature this plugin has;
      # say the word if you want those wired back in via a separate plugin.
      set -g @tmux-gruvbox 'dark256'
    '';
  };

  hm.xdg.configFile = {
    "tmux/plugins/tmux-which-key/config.yaml".source = pkgs.writers.writeYAML "tmux-which-key-config" {
      command_alias_start_index = 200;
    };
  };
}
