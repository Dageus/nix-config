{ pkgs, ... }:
{
  hm.programs.nixvim = {
    plugins.indent-blankline.enable = true;

    plugins.tmux-navigator.enable = true;

    extraPlugins = with pkgs.vimPlugins; [
      friendly-snippets
      vim-dispatch
      vim-test
    ];

    extraConfigVim = ''
      let test#strategy = 'vimterminal'
      let test#python#runner = 'pytest'
    '';
  };
}
