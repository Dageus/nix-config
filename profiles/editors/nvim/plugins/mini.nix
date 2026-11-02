{ pkgs, ... }:
{
  # mini.nvim's individual modules are mostly plain setup() calls, but a
  # handful (ai's treesitter-based
  # custom_textobjects, hipatterns' hex_color generator, pick's registry)
  # are genuine Lua, not static config — so the whole ecosystem is ported as
  # one block via extraConfigLua rather than split half into
  # `plugins.mini.modules` and half into escape hatches. mini-clue is the
  # one module nixvim gives a dedicated top-level option for
  # (`plugins.mini-clue`, not `plugins.mini.modules.clue`), so that part
  # *is* declarative. mini.statusline lives in ./statusline.nix.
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

      -- Per-directory auto session: plain `nvim` (no file args) resumes where
      -- you left off in this directory, and quitting saves it. Stored in
      -- stdpath('data')/session, so no Session.vim litters the repo. `nvim
      -- file` / git's commit editor never touch it (argc > 0).
      if vim.fn.argc() == 0 then
        local name = vim.fn.getcwd():gsub('/', '%%') .. '.vim'
        local path = MiniSessions.config.directory .. '/' .. name
        vim.api.nvim_create_autocmd('VimEnter', {
          nested = true, -- so restored buffers fire FileType/LSP autocmds
          once = true,
          callback = function()
            if vim.fn.filereadable(path) == 1 then
              MiniSessions.read(name, { verbose = false })
            end
          end,
        })
        vim.api.nvim_create_autocmd('VimLeavePre', {
          callback = function()
            -- Don't save a session of just the start screen / empty buffer
            local real = vim.tbl_filter(function(b)
              return vim.bo[b].buflisted and vim.api.nvim_buf_get_name(b) ~= '''
            end, vim.api.nvim_list_bufs())
            if #real > 0 then MiniSessions.write(name, { verbose = false }) end
          end,
        })
      end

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

      -- setup() is what creates the `MiniFiles` global the keymaps use
      require('mini.files').setup()

      require('mini.jump').setup()
      require('mini.splitjoin').setup()
      require('mini.surround').setup()
      require('mini.test').setup()
      require('mini.trailspace').setup()
      require('mini.visits').setup()
    '';
  };
}
