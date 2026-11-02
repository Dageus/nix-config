{ lib, ... }:
{
  # mini.statusline with a custom `active` layout styled like tmux-gruvbox:
  # the same powerline glyphs (hard U+E0B0 / U+E0B2, soft U+E0B1 / U+E0B3)
  # and the same gruvbox dark palette, so nvim and tmux read as one design.
  #
  #   [ MODE ]> [ branch +1 ~2 -3 ]> [ path/to/file * ]>   @q  3/10
  #     <[ E2 W1 | lua_ls ]<[ ftype-icon ]<[ 12:5 | 42% ]
  #   A = mode colour, B = bg2, C = bg1, middle = transparent
  #
  # Glyphs are written as \u{...} escapes, not literal characters: the literal
  # private-use glyphs were silently lost once during the nixvim migration.
  # Sections collapse as the window narrows (tmux splits), via is_truncated.
  #
  # mkAfter: the colorscheme (colorscheme.nix) may set MiniStatuslineMode* and
  # fires no ColorScheme event, so this must run after it to keep gruvbox.
  hm.programs.nixvim.extraConfigLua = lib.mkAfter ''
    do
      local sl = require('mini.statusline')

      -- gruvbox dark (same values tmux-gruvbox's dark256 palette uses)
      local c = {
        bg0 = '#282828', bg1 = '#3c3836', bg2 = '#504945',
        fg1 = '#ebdbb2', fg3 = '#bdae93', gray = '#928374',
        red = '#fb4934', green = '#b8bb26', yellow = '#fabd2f',
        blue = '#83a598', aqua = '#8ec07c', orange = '#fe8019',
      }
      local mode_colors = {
        MiniStatuslineModeNormal = c.orange,
        MiniStatuslineModeInsert = c.blue,
        MiniStatuslineModeVisual = c.yellow,
        MiniStatuslineModeReplace = c.red,
        MiniStatuslineModeCommand = c.green,
        MiniStatuslineModeOther = c.aqua,
      }
      local sym = {
        right = '\u{e0b0}', right_thin = '\u{e0b1}',
        left = '\u{e0b2}', left_thin = '\u{e0b3}',
        branch = '\u{e0a0}', modified = '\u{25cf}', readonly = '\u{f023}',
        error = '\u{f057}', warn = '\u{f071}', info = '\u{f05a}', hint = '\u{f0335}',
        lsp = '\u{f012d}', search = '\u{f002}', record = '\u{f111}',
      }

      -- Highlight groups. `:colorscheme` wipes custom groups, so they're
      -- (re)defined on ColorScheme; separator groups are created lazily.
      local sep_cache = {}
      local function define_hl()
        sep_cache = {}
        for group, color in pairs(mode_colors) do
          vim.api.nvim_set_hl(0, group, { fg = c.bg0, bg = color, bold = true })
        end
        local hl = {
          StlB = { fg = c.fg1, bg = c.bg2 },
          StlC = { fg = c.fg3, bg = c.bg1 },
          StlFill = { fg = c.orange, bg = 'NONE' },
          StlInactive = { fg = c.gray, bg = 'NONE' },
          StlAdd = { fg = c.green, bg = c.bg2 },
          StlChange = { fg = c.yellow, bg = c.bg2 },
          StlDelete = { fg = c.red, bg = c.bg2 },
          StlError = { fg = c.red, bg = c.bg1 },
          StlWarn = { fg = c.yellow, bg = c.bg1 },
          StlInfo = { fg = c.blue, bg = c.bg1 },
          StlHint = { fg = c.aqua, bg = c.bg1 },
          StlModified = { fg = c.orange, bg = c.bg1 },
        }
        for name, spec in pairs(hl) do vim.api.nvim_set_hl(0, name, spec) end
      end
      define_hl()
      local group = vim.api.nvim_create_augroup('custom-statusline', { clear = true })
      vim.api.nvim_create_autocmd('ColorScheme', { group = group, callback = define_hl })

      -- Separator coloured fg=`from`, bg=`to`, so the glyph "flows" between blocks
      local function sep(glyph, from, to)
        local name = ('StlSep_%s_%s'):format((from:gsub('#', "")), (to:gsub('#', "")))
        if not sep_cache[name] then
          vim.api.nvim_set_hl(0, name, { fg = from, bg = to })
          sep_cache[name] = true
        end
        return ('%%#%s#%s'):format(name, glyph)
      end

      -- Statusline strings treat % specially
      local function esc(s) return (s:gsub('%%', '%%%%')) end

      local function git_section(trunc)
        local git = vim.b.minigit_summary
        if trunc(60) or not git or not git.head_name then return "" end
        local out = ('%s %s'):format(sym.branch, esc(git.head_name))
        local diff = vim.b.minidiff_summary
        if diff and not trunc(100) then
          if (diff.add or 0) > 0 then out = out .. ' %#StlAdd#+' .. diff.add end
          if (diff.change or 0) > 0 then out = out .. ' %#StlChange#~' .. diff.change end
          if (diff.delete or 0) > 0 then out = out .. ' %#StlDelete#-' .. diff.delete end
          out = out .. '%#StlB#'
        end
        return out
      end

      local function file_section(trunc)
        local name = vim.fn.expand(trunc(80) and '%:t' or '%:~:.')
        if name == "" then name = '[No Name]' end
        name = esc(name)
        if vim.bo.modified then name = name .. ' %#StlModified#' .. sym.modified .. '%#StlC#' end
        if vim.bo.readonly or not vim.bo.modifiable then name = name .. ' ' .. sym.readonly end
        return name
      end

      local function diagnostics_section()
        local count = vim.diagnostic.count(0)
        local S = vim.diagnostic.severity
        local parts = {}
        for _, d in ipairs({
          { S.ERROR, 'StlError', sym.error }, { S.WARN, 'StlWarn', sym.warn },
          { S.INFO, 'StlInfo', sym.info }, { S.HINT, 'StlHint', sym.hint },
        }) do
          local n = count[d[1]] or 0
          if n > 0 then table.insert(parts, ('%%#%s#%s %d'):format(d[2], d[3], n)) end
        end
        return table.concat(parts, ' ')
      end

      local function lsp_section(trunc)
        local names = {}
        for _, client in ipairs(vim.lsp.get_clients({ bufnr = 0 })) do
          table.insert(names, client.name)
        end
        if #names == 0 then return "" end
        if trunc(100) then return sym.lsp end
        return sym.lsp .. ' ' .. esc(table.concat(names, ','))
      end

      local function filetype_section()
        local parts = {}

        local ft = vim.bo.filetype
        if ft ~= "" then
          local icon = MiniIcons and MiniIcons.get('filetype', ft) or ""
          if icon ~= "" then
            table.insert(parts, icon)
          end
        end

        local enc = vim.bo.fileencoding
        if enc ~= "" and enc ~= 'utf-8' then
          table.insert(parts, enc)
        end

        local fmt = vim.bo.fileformat
        if fmt ~= 'unix' then
          table.insert(parts, fmt)
        end

        local result = table.concat(parts, " ")

        -- Return the formatted string with a trailing space, or an empty string if nothing was active
        return result ~= "" and (result .. " ") or ""
      end

      -- local function filetype_section()
      --   local ft = vim.bo.filetype
      --   local out = ""
      --   if ft ~= "" then
      --     local icon = MiniIcons and MiniIcons.get('filetype', ft) or ""
      --     out = icon -- icon only; LSP name + file extension already say the language
      --   end
      --   -- Only worth space when unusual
      --   local enc = vim.bo.fileencoding
      --   if enc ~= "" and enc ~= 'utf-8' then out = out .. ' ' .. enc end
      --   if vim.bo.fileformat ~= 'unix' then out = out .. ' ' .. vim.bo.fileformat end
      --   return out
      -- end

      -- Transient info shown in the transparent middle: macro recording,
      -- search match count, LSP progress.
      local function middle_section(trunc)
        local parts = {}
        local reg = vim.fn.reg_recording()
        if reg ~= "" then table.insert(parts, sym.record .. ' @' .. reg) end
        local search = sl.section_searchcount({ trunc_width = 60 })
        if search ~= "" then table.insert(parts, sym.search .. ' ' .. search) end
        if not trunc(100) then
          local progress = vim.ui.progress_status and vim.ui.progress_status() or ""
          if progress ~= "" then table.insert(parts, esc(progress)) end
        end
        return table.concat(parts, '  ')
      end

      local function active()
        local trunc = function(w) return sl.is_truncated(w) end
        local mode, mode_hl = sl.section_mode({ trunc_width = 120 })
        local mode_bg = mode_colors[mode_hl] or c.orange

        -- Left: A  B  C
        local git = git_section(trunc)
        local left = ('%%#%s# %s '):format(mode_hl, mode:upper())
        if git ~= "" then
          left = left .. sep(sym.right, mode_bg, c.bg2) .. '%#StlB# ' .. git .. ' '
            .. sep(sym.right, c.bg2, c.bg1)
        else
          left = left .. sep(sym.right, mode_bg, c.bg1)
        end
        left = left .. '%#StlC# ' .. file_section(trunc) .. ' ' .. sep(sym.right, c.bg1, 'NONE')

        -- Right:  C  B  A
        local diag, lsp = diagnostics_section(), lsp_section(trunc)
        local right = ""
        local prev = 'NONE'
        if diag ~= "" or lsp ~= "" then
          local thin = (diag ~= "" and lsp ~= "") and (' %#StlC#' .. sym.left_thin .. ' ') or ""
          right = sep(sym.left, c.bg1, prev) .. '%#StlC# ' .. diag .. thin .. '%#StlC#' .. lsp .. ' '
          prev = c.bg1
        end
        local ft = filetype_section()
        if ft ~= "" then
          right = right .. sep(sym.left, c.bg2, prev) .. '%#StlB# ' .. ft .. ' '
          prev = c.bg2
        end
        local location = trunc(60) and '%l:%v' or ('%l:%v ' .. sym.left_thin .. ' %p%%')
        right = right .. sep(sym.left, mode_bg, prev)
          .. ('%%#%s# %s '):format(mode_hl, location)

        local middle = middle_section(trunc)
        return left .. '%#StlFill#' .. '%=' .. middle .. (middle ~= "" and '  ' or "") .. right
      end

      local function inactive()
        local name = vim.fn.expand('%:~:.')
        if name == "" then name = '[No Name]' end
        return '%#StlInactive#  ' .. esc(name) .. (vim.bo.modified and (' ' .. sym.modified) or "") .. '%='
      end

      sl.setup({ content = { active = active, inactive = inactive } })

      -- Redraw on state mini.statusline doesn't watch by itself
      vim.api.nvim_create_autocmd(
        { 'RecordingEnter', 'RecordingLeave', 'DiagnosticChanged', 'LspAttach', 'LspDetach' },
        { group = group, callback = function() vim.schedule(vim.cmd.redrawstatus) end }
      )
    end
  '';
}
