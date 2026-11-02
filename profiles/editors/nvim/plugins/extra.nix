{ pkgs, ... }:
{
  hm.programs.nixvim = {
    plugins.indent-blankline.enable = true;

    # nvim half of vim-tmux-navigator (tmux half in profiles/shell/tmux/plugins.nix):
    # C-h/j/k/l move between nvim splits, then fall through to tmux panes
    plugins.tmux-navigator.enable = true;

    # NOTE: friendly-snippets is a snippet *collection*, not a snippet
    # engine — it needs something like luasnip's vscode-format loader to
    # actually load its files. Neither luasnip nor that loader exist
    # anywhere in the original config either (cmp uses the native
    # `vim.snippet.expand`), so this was already inert there. Installed
    # here for parity, but it isn't doing anything until it's wired up.
    extraPlugins = with pkgs.vimPlugins; [
      friendly-snippets
      vim-dispatch
      vim-test
    ];

    extraConfigVim = ''
      " NOTE: the original pointed this at the 'neoterm' strategy, but
      " neoterm was never actually installed (not in nvim-pack-lock.json) —
      " that made every :Test* command silently no-op. Using the built-in
      " 'vimterminal' strategy instead, so these commands actually work.
      let test#strategy = 'vimterminal'
      let test#python#runner = 'pytest'
    '';
  };
}
