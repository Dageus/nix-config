{ ... }:
{
  # The original config kept this under a hand-rolled global `Config` table
  # (part of the vim.pack lazy-loading scaffolding that doesn't apply under
  # nixvim — see plugins/default.nix). Only the one function anything still
  # calls (the <leader>gg keymap) is kept, under the same name so that
  # keymap didn't need rewriting.
  hm.programs.nixvim.extraConfigLua = ''
    _G.Config = _G.Config or {}

    -- Tabpage with lazygit
    Config.open_lazygit = function()
      vim.cmd('tabedit')
      vim.cmd('setlocal nonumber signcolumn=no')

      -- Unset vim environment variables to be able to call `vim` without errors.
      -- Use custom --git-dir/--work-tree to be able to open inside symlinked submodules.
      vim.fn.termopen(
        'VIMRUNTIME= VIM= lazygit --git-dir=$(git rev-parse --git-dir) --work-tree=$(realpath .)',
        {
          on_exit = function()
            vim.cmd('silent! :checktime')
            vim.cmd('silent! :bw')
          end,
        }
      )
      vim.cmd('startinsert')
      vim.b.minipairs_disable = true
    end
  '';
}
