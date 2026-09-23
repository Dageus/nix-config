{ pkgs, ... }:
{
  # kanagawa.nvim's `overrides` and the post-load colour lookups are genuine
  # Lua functions/API calls, not static config, so the whole colorscheme
  # setup is ported as one faithful Lua block rather than split across
  # nixvim's declarative surface. transparent.nvim *is* fully declarative in
  # nixvim, so that part uses the real option.
  #
  # NOTE: `cyberdream.nvim` was installed in the original config but never
  # actually activated (only `Kanagawa.load('wave')` ran) — dropped as inert,
  # not a behaviour change.
  hm.programs.nixvim = {
    extraPlugins = [ pkgs.vimPlugins.kanagawa-nvim ];

    plugins.transparent = {
      enable = true;
      settings = {
        extra_groups = [
          "NormalFloat"
          "MiniPickBorder"
          "FloatBorder"
          "CmpPmenu"
          "Pmenu" # The PUM background
          "PmenuBorder" # The PUM border
          "PmenuThumb" # The scrollbar handle
        ];
        exclude_groups = [
          "MiniPickTargetLine"
          "MiniPickMatchCurrent"
        ];
      };
    };

    extraConfigLua = ''
      local Kanagawa = require('kanagawa')
      Kanagawa.setup({
        overrides = function(colors)
          return {
            MiniPickTargetLine = { bg = colors.palette.carpYellow, bold = true },
          }
        end,
      })
      Kanagawa.load('wave')

      -- The original set MiniPickTargetLine in three places (mini.lua,
      -- here, and init.lua's own trailing code). Traced the actual load
      -- order (mini.lua's isn't deferred, and init.lua's trailing code runs
      -- after every require() returns) — this fg=#FFA066 bold+underline
      -- version is the one that's chronologically last and actually wins on
      -- screen; the carpYellow `overrides` above and this block's
      -- kanagawa-colors lookup both get overwritten by it, so only this one
      -- is kept.
      vim.api.nvim_set_hl(0, 'MiniPickTargetLine', {
        fg = '#FFA066',
        bold = true,
        underline = true,
        force = true,
      })

      -- Custom highlights (originally scattered across init.lua/mini.lua).
      -- The original used one purple accent (#938aa9) across the statusline
      -- mode badge, completion border, and mini.files cursor line — swapped
      -- all three to gruvbox's signature bright orange (#fe8019) rather than
      -- just the statusline, so the accent stays consistent instead of one
      -- orange badge next to a still-purple completion menu. Kanagawa stays
      -- the base colorscheme; this is just the accent colour.
      vim.api.nvim_set_hl(
        0,
        'MiniStatuslineModeNormal',
        { fg = '#1d2021', bg = '#fe8019', bold = true }
      )

      -- Sharp orange border for completion
      vim.api.nvim_set_hl(0, 'PmenuBorder', { fg = '#fe8019', bg = 'NONE' })
      vim.api.nvim_set_hl(0, 'PmenuSel', { bg = '#2D2D2D', fg = 'NONE' })
      vim.api.nvim_set_hl(0, 'PmenuExtra', { bg = 'NONE' })
      vim.api.nvim_set_hl(0, 'PmenuKind', { bg = 'NONE', italic = true })

      vim.api.nvim_set_hl(0, 'MiniFilesCursorLine', {
        fg = '#fe8019',
        bold = true,
        bg = 'NONE',
        force = true,
      })

      -- Inject the highlight into mini.files windows when they open
      vim.api.nvim_create_autocmd('User', {
        pattern = 'MiniFilesWindowOpen',
        desc = 'Highlight current line in mini.files for transparent backgrounds',
        callback = function(args)
          local win_id = args.data.win_id
          vim.wo[win_id].winhighlight = 'CursorLine:MiniFilesCursorLine'
        end,
      })
    '';
  };
}
