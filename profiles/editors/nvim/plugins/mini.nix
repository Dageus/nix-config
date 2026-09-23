{ pkgs, ... }:
{
  # mini.nvim's individual modules are mostly plain setup() calls, but a
  # handful (statusline's content functions, ai's treesitter-based
  # custom_textobjects, hipatterns' hex_color generator, pick's registry)
  # are genuine Lua, not static config — so the whole ecosystem is ported as
  # one block via extraConfigLua rather than split half into
  # `plugins.mini.modules` and half into escape hatches. mini-clue is the
  # one module nixvim gives a dedicated top-level option for
  # (`plugins.mini-clue`, not `plugins.mini.modules.clue`), so that part
  # *is* declarative.
  #
  # NOTE: mini.files is deliberately left without an explicit .setup() call,
  # matching the original — MiniFiles.open()/close()/reveal_cwd() work off
  # plain `require()` already, so this isn't an omission.
  hm.programs.nixvim = {
    extraPlugins = [ pkgs.vimPlugins.mini-nvim ];

    plugins.mini-clue = {
      enable = true;
      settings = {
        clues = [
          {
            mode = "n";
            keys = "<Leader>b";
            desc = "+Buffer";
          }
          {
            mode = "n";
            keys = "<Leader>e";
            desc = "+Explore";
          }
          {
            mode = "n";
            keys = "<Leader>f";
            desc = "+Find";
          }
          {
            mode = "n";
            keys = "<Leader>g";
            desc = "+Git";
          }
          {
            mode = "n";
            keys = "<Leader>l";
            desc = "+Language";
          }
          {
            mode = "n";
            keys = "<Leader>L";
            desc = "+Lua/Log";
          }
          {
            mode = "n";
            keys = "<Leader>m";
            desc = "+Map";
          }
          {
            mode = "n";
            keys = "<Leader>o";
            desc = "+Other";
          }
          {
            mode = "n";
            keys = "<Leader>r";
            desc = "+R";
          }
          {
            mode = "n";
            keys = "<Leader>s";
            desc = "+Session";
          }
          {
            mode = "n";
            keys = "<Leader>t";
            desc = "+Terminal/Minitest";
          }
          {
            mode = "n";
            keys = "<Leader>T";
            desc = "+Test";
          }
          {
            mode = "n";
            keys = "<Leader>u";
            desc = "+Undo";
          }
          {
            mode = "n";
            keys = "<Leader>v";
            desc = "+Visits";
          }
          {
            mode = "x";
            keys = "<Leader>g";
            desc = "+Git";
          }
          {
            mode = "x";
            keys = "<Leader>l";
            desc = "+Language";
          }
          {
            mode = "x";
            keys = "<Leader>r";
            desc = "+R";
          }
          { __raw = "require('mini.clue').gen_clues.builtin_completion()"; }
          { __raw = "require('mini.clue').gen_clues.g()"; }
          { __raw = "require('mini.clue').gen_clues.marks()"; }
          { __raw = "require('mini.clue').gen_clues.registers()"; }
          { __raw = "require('mini.clue').gen_clues.square_brackets()"; }
          { __raw = "require('mini.clue').gen_clues.windows({ submode_resize = true })"; }
          { __raw = "require('mini.clue').gen_clues.z()"; }
        ];
        triggers = [
          {
            mode = [
              "n"
              "x"
            ];
            keys = "<Leader>";
          }
          {
            mode = "n";
            keys = "\\";
          }
          {
            mode = [
              "n"
              "x"
            ];
            keys = "[";
          }
          {
            mode = [
              "n"
              "x"
            ];
            keys = "]";
          }
          {
            mode = "i";
            keys = "<C-x>";
          }
          {
            mode = [
              "n"
              "x"
            ];
            keys = "g";
          }
          {
            mode = [
              "n"
              "x"
            ];
            keys = "'";
          }
          {
            mode = [
              "n"
              "x"
            ];
            keys = "`";
          }
          {
            mode = [
              "n"
              "x"
            ];
            keys = "\"";
          }
          {
            mode = [
              "i"
              "c"
            ];
            keys = "<C-r>";
          }
          {
            mode = "n";
            keys = "<C-w>";
          }
          {
            mode = [
              "n"
              "x"
            ];
            keys = "s";
          }
          {
            mode = [
              "n"
              "x"
            ];
            keys = "z";
          }
        ];
      };
    };

    extraConfigLua = ''
      require('mini.icons').setup({
        use_file_extension = function(ext, _)
          local suf3, suf4 = ext:sub(-3), ext:sub(-4)
          return suf3 ~= 'scm'
              and suf3 ~= 'txt'
              and suf3 ~= 'yml'
              and suf4 ~= 'json'
              and suf4 ~= 'yaml'
        end,
      })
      MiniIcons.mock_nvim_web_devicons()
      MiniIcons.tweak_lsp_kind()

      do
        local predicate = function(notif)
          if not (notif.data.source == 'lsp_progress' and notif.data.client_name == 'lua_ls') then
            return true
          end
          return notif.msg:find('Diagnosing') == nil
              and notif.msg:find('semantic tokens') == nil
        end
        local custom_sort = function(notif_arr)
          return MiniNotify.default_sort(vim.tbl_filter(predicate, notif_arr))
        end
        require('mini.notify').setup({ content = { sort = custom_sort } })
      end

      require('mini.sessions').setup()
      require('mini.starter').setup()

      require('mini.statusline').setup({
        content = {
          active = function()
            local mode, mode_hl = MiniStatusline.section_mode({ trunc_width = 120 })
            local git = MiniStatusline.section_git({ trunc_width = 40 })

            local function get_bg(hl_group)
              local hl = vim.api.nvim_get_hl(0, { name = hl_group, link = false })
              return hl.bg and string.format('#%06x', hl.bg) or 'NONE'
            end
            local function get_fg(hl_group)
              local hl = vim.api.nvim_get_hl(0, { name = hl_group, link = false })
              return hl.fg and string.format('#%06x', hl.fg) or 'NONE'
            end

            local dev_bg = get_bg('MiniStatuslineDevinfo')
            local err_fg = get_fg('DiagnosticError')
            local warn_fg = get_fg('DiagnosticWarn')

            vim.api.nvim_set_hl(0, 'StDiagError', { fg = err_fg, bg = dev_bg })
            vim.api.nvim_set_hl(0, 'StDiagWarn', { fg = warn_fg, bg = dev_bg })

            local function get_diagnostics()
              local count = vim.diagnostic.count(0)
              local errors = count[vim.diagnostic.severity.ERROR] or 0
              local warnings = count[vim.diagnostic.severity.WARN] or 0
              local items = {}
              if errors > 0 then table.insert(items, '%#StDiagError#X ' .. errors) end
              if warnings > 0 then table.insert(items, '%#StDiagWarn#! ' .. warnings) end
              return table.concat(items, ' ')
            end
            local diag_str = get_diagnostics()

            local filename = vim.fn.expand('%:t')
            if filename == ''' then filename = '[No Name]' end
            if vim.bo.modified then filename = filename .. ' [+]' end
            if vim.bo.readonly then filename = filename .. ' [RO]' end

            local progress = vim.ui.progress_status() or '''
            local dev_info = git
            if diag_str ~= ''' then
              dev_info = (git ~= ''' and (git .. '  ') or ''') .. diag_str
            end
            if progress ~= ''' then
              dev_info = (dev_info ~= ''' and (dev_info .. '  ') or ''') .. progress
            end

            local mode_bg = get_bg(mode_hl)
            local file_bg = get_bg('MiniStatuslineFilename')
            local info_bg = get_bg('MiniStatuslineFileinfo')
            local status_bg = get_bg('StatusLine')

            vim.api.nvim_set_hl(0, 'StModeToDev', { fg = mode_bg, bg = dev_bg })
            vim.api.nvim_set_hl(0, 'StModeToFile', { fg = mode_bg, bg = file_bg })
            vim.api.nvim_set_hl(0, 'StDevToFile', { fg = dev_bg, bg = file_bg })
            vim.api.nvim_set_hl(0, 'StFileToMid', { fg = file_bg, bg = status_bg })
            vim.api.nvim_set_hl(0, 'StMidToInfo', { fg = info_bg, bg = status_bg })
            vim.api.nvim_set_hl(0, 'StInfoToMode', { fg = mode_bg, bg = info_bg })

            local left = string.format('%%#%s# %s %%#StModeToDev#', mode_hl, mode:upper())
            if dev_info ~= ''' then
              left = left .. string.format('%%#MiniStatuslineDevinfo# %s %%#StDevToFile#', dev_info)
            end
            left = left .. string.format('%%#MiniStatuslineFilename# %s %%#StFileToMid#', filename)

            local encoding = vim.bo.fenc ~= ''' and vim.bo.fenc or vim.o.enc
            local filetype = vim.bo.filetype
            local lsp_status = #vim.lsp.get_clients({ bufnr = 0 }) > 0 and '󰄭 ' or '''

            local right_info = string.format('%s  %s  %s', encoding, lsp_status, filetype)
            local location = string.format('%s', '%l:%c')

            local right = string.format(
              '%%#StMidToInfo#%%#MiniStatuslineFileinfo# %s %%#StInfoToMode#%%#%s# %s ',
              right_info,
              mode_hl,
              location
            )

            return left .. '%=' .. right
          end,

          inactive = function()
            local filename = vim.fn.expand('%:t')
            if filename == ''' then filename = '[No Name]' end
            return '%#MiniStatuslineInactive# ' .. filename .. '%='
          end,
        },
      })

      require('mini.extra').setup()

      do
        local ai = require('mini.ai')
        ai.setup({
          custom_textobjects = {
            B = MiniExtra.gen_ai_spec.buffer(),
            f = ai.gen_spec.treesitter({ a = '@function.outer', i = '@function.inner' }),
            c = ai.gen_spec.treesitter({ a = '@class.outer', i = '@class.inner' }),
            o = ai.gen_spec.treesitter({ a = '@block.outer', i = '@block.inner' }),
          },
          search_method = 'cover',
        })
      end

      require('mini.align').setup()
      require('mini.bracketed').setup()
      require('mini.bufremove').setup()
      require('mini.cmdline').setup()
      require('mini.comment').setup()
      require('mini.cursorword').setup()
      require('mini.diff').setup()
      require('mini.doc').setup()
      require('mini.git').setup()

      do
        local hipatterns = require('mini.hipatterns')
        hipatterns.setup({
          highlighters = {
            todo = { pattern = '%f[%w]()TODO:()', group = 'MiniHipatternsTodo' },
            note = { pattern = '%f[%w]()NOTE:()', group = 'MiniHipatternsNote' },
            hack = { pattern = '%f[%w]()HACK:()', group = 'MiniHipatternsHack' },
            fixme = { pattern = '%f[%w]()FIXME:()', group = 'MiniHipatternsFixme' },
            bug = { pattern = '%f[%w]()BUG:()', group = 'MiniHipatternsFixme' },
            warning = { pattern = '%f[%w]()WARNING:()', group = 'MiniHipatternsHack' },
            hex_color = hipatterns.gen_highlighter.hex_color(),
          },
        })
      end

      require('mini.pairs').setup({
        modes = { insert = true, command = true, terminal = false },
      })

      require('mini.pick').setup()
      MiniPick.registry.projects = function()
        local cwd = vim.fn.expand('~/Desktop/projects')
        local choose = function(item)
          vim.schedule(function() MiniPick.builtin.files(nil, { source = { cwd = item.path } }) end)
        end
        return MiniExtra.pickers.explorer({ cwd = cwd }, { source = { choose = choose } })
      end

      require('mini.files')

      require('mini.jump').setup()
      require('mini.splitjoin').setup()
      require('mini.surround').setup()
      require('mini.test').setup()
      require('mini.trailspace').setup()
      require('mini.visits').setup()
    '';
  };
}
