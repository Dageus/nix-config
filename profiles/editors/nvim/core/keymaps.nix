{ ... }:
let
  # `nmap`/`xmap` shorthand matching the leader-prefixed structure of the
  # original config, just as plain nix data instead of a Lua helper function.
  nmapLeader = suffix: action: desc: {
    mode = "n";
    key = "<Leader>" + suffix;
    inherit action;
    options.desc = desc;
  };
  xmapLeader = suffix: action: desc: {
    mode = "x";
    key = "<Leader>" + suffix;
    inherit action;
    options.desc = desc;
  };
in
{
  # Dropped from the original (dead in the source config too, not lost in translation):
  #  - <leader>ek/em/eo/ep: pointed at `plugin/{20_keymaps,30_mini,10_options,40_plugins}.lua`,
  #    files that don't exist anywhere in ~/nvim (looks like leftovers from an
  #    older, numbered file layout). <leader>ei (`$MYVIMRC`) is dropped too,
  #    since nixvim's init.lua is generated read-only in the nix store —
  #    "editing the config" now means editing this repo.
  #  - <leader>ss (normal+visual): called `:TREPLSendLine`/`:TREPLSendSelection`,
  #    commands from the `neoterm` plugin, which was never actually installed
  #    (not in nvim-pack-lock.json). vim-test's `test#strategy` was also set to
  #    `'neoterm'` for the same missing plugin — see extra.nix, set to the
  #    built-in `'vimterminal'` strategy instead so vim-test actually works.
  #  - <leader>ta/tf/tl/ts: mini.test (for testing mini.nvim's own plugins,
  #    not your code) plus <leader>ts, which called `Config.minitest_screenshots`,
  #    a function that was never defined anywhere. <leader>tT/tt (terminal
  #    splits) and the T-prefix vim-test keymaps are kept.
  #  - <leader>u (`:Undotree`): the `undotree` plugin was never installed
  #    either. Say the word if you want it added for real.
  hm.programs.nixvim.keymaps = [
    # Basic mappings ==========================================================
    {
      mode = "t";
      key = "<C-h>";
      action = "<C-\\><C-N><C-w>h";
      options.desc = "Exit terminal mode to the left window";
    }

    {
      mode = "n";
      key = "[d";
      action = "<Cmd>lua vim.diagnostic.goto_prev()<CR>";
      options.desc = "Go to previous [D]iagnostic message";
    }
    {
      mode = "n";
      key = "]d";
      action = "<Cmd>lua vim.diagnostic.goto_next()<CR>";
      options.desc = "Go to next [D]iagnostic message";
    }
    {
      mode = "n";
      key = "<leader>e";
      action = "<Cmd>lua vim.diagnostic.open_float()<CR>";
      options.desc = "Show diagnostic [E]rror messages";
    }
    {
      mode = "n";
      key = "<leader>q";
      action = "<Cmd>lua vim.diagnostic.setloclist()<CR>";
      options.desc = "Open diagnostic [Q]uickfix list";
    }

    # Move focus to windows
    {
      mode = "n";
      key = "<C-h>";
      action = "<C-w><C-h>";
      options.desc = "Move focus to the left window";
    }
    {
      mode = "n";
      key = "<C-l>";
      action = "<C-w><C-l>";
      options.desc = "Move focus to the right window";
    }
    {
      mode = "n";
      key = "<C-j>";
      action = "<C-w><C-j>";
      options.desc = "Move focus to the lower window";
    }
    {
      mode = "n";
      key = "<C-k>";
      action = "<C-w><C-k>";
      options.desc = "Move focus to the upper window";
    }

    {
      mode = "n";
      key = "<Esc>";
      action = "<cmd>nohlsearch<CR>";
    }

    # Incremental tree-sitter selection (genuine branching logic, kept as Lua)
    {
      mode = [
        "n"
        "x"
      ];
      key = "<CR>";
      action.__raw = ''
        function()
          if vim.fn.mode() == 'n' then
            vim.cmd('normal! v')
            vim.cmd('normal! in')
          else
            vim.cmd('normal! an')
          end
        end
      '';
      options.desc = "Increment selection";
    }
    {
      mode = "x";
      key = "<BS>";
      action.__raw = ''
        function()
          vim.cmd('normal! in')
        end
      '';
      options.desc = "Decrement selection";
    }

    # b is for 'Buffer' ========================================================
    (nmapLeader "ba" "<Cmd>b#<CR>" "Alternate")
    (nmapLeader "bd" "<Cmd>lua MiniBufremove.delete()<CR>" "Delete")
    (nmapLeader "bD" "<Cmd>lua MiniBufremove.delete(0, true)<CR>" "Delete!")
    (nmapLeader "bs" "<Cmd>lua vim.api.nvim_win_set_buf(0, vim.api.nvim_create_buf(true, true))<CR>" "Scratch")
    (nmapLeader "bw" "<Cmd>lua MiniBufremove.wipeout()<CR>" "Wipeout")
    (nmapLeader "bW" "<Cmd>lua MiniBufremove.wipeout(0, true)<CR>" "Wipeout!")

    # e is for 'Explore' and 'edit' ===========================================
    (nmapLeader "ed" "<Cmd>lua MiniFiles.open()<CR>" "Directory")
    (nmapLeader "ef" "<Cmd>lua MiniFiles.open(vim.api.nvim_buf_get_name(0))<CR>" "File directory")
    (nmapLeader "en" "<Cmd>lua MiniNotify.show_history()<CR>" "Notifications")
    (
      nmapLeader "eq"
        "<Cmd>lua vim.cmd(vim.fn.getqflist({ winid = true }).winid ~= 0 and 'cclose' or 'copen')<CR>"
        "Quickfix"
    )
    (
      nmapLeader "eQ"
        "<Cmd>lua vim.cmd(vim.fn.getloclist(0, { winid = true }).winid ~= 0 and 'lclose' or 'lopen')<CR>"
        "Locations"
    )

    # f is for 'Fuzzy find' ===================================================
    (nmapLeader "f/" ''<Cmd>Pick history scope="/"<CR>'' ''"/" history'')
    (nmapLeader "f:" ''<Cmd>Pick history scope=":"<CR>'' ''":" history'')
    (nmapLeader "fa" ''<Cmd>Pick git_hunks scope="staged"<CR>'' "Added hunks (all)")
    (nmapLeader "fA" ''<Cmd>Pick git_hunks path="%" scope="staged"<CR>'' "Added hunks (buf)")
    (nmapLeader "fb" "<Cmd>Pick buffers<CR>" "Buffers")
    (nmapLeader "fc" "<Cmd>Pick git_commits<CR>" "Commits (all)")
    (nmapLeader "fC" ''<Cmd>Pick git_commits path="%"<CR>'' "Commits (buf)")
    (nmapLeader "fd" ''<Cmd>Pick diagnostic scope="all"<CR>'' "Diagnostic workspace")
    (nmapLeader "fD" ''<Cmd>Pick diagnostic scope="current"<CR>'' "Diagnostic buffer")
    (nmapLeader "ff" "<Cmd>Pick files<CR>" "Files")
    (nmapLeader "fg" "<Cmd>Pick grep_live<CR>" "Grep live")
    (nmapLeader "fG" ''<Cmd>Pick grep pattern="<cword>"<CR>'' "Grep current word")
    (nmapLeader "fh" "<Cmd>Pick help<CR>" "Help tags")
    (nmapLeader "fH" "<Cmd>Pick hl_groups<CR>" "Highlight groups")
    (nmapLeader "fl" ''<Cmd>Pick buf_lines scope="all"<CR>'' "Lines (all)")
    (nmapLeader "fL" ''<Cmd>Pick buf_lines scope="current"<CR>'' "Lines (buf)")
    (nmapLeader "fm" "<Cmd>Pick git_hunks<CR>" "Modified hunks (all)")
    (nmapLeader "fM" ''<Cmd>Pick git_hunks path="%"<CR>'' "Modified hunks (buf)")
    (nmapLeader "fr" "<Cmd>Pick resume<CR>" "Resume")
    (nmapLeader "fp" "<Cmd>Pick projects<CR>" "Projects")
    (nmapLeader "fR" ''<Cmd>Pick lsp scope="references"<CR>'' "References (LSP)")
    (nmapLeader "fs" ''<Cmd>Pick lsp scope="workspace_symbol_live"<CR>'' "Symbols workspace (live)")
    (nmapLeader "fS" ''<Cmd>Pick lsp scope="document_symbol"<CR>'' "Symbols document")
    (nmapLeader "fv" ''<Cmd>Pick visit_paths cwd=""<CR>'' "Visit paths (all)")
    (nmapLeader "fV" "<Cmd>Pick visit_paths<CR>" "Visit paths (cwd)")

    # g is for 'Git' ==========================================================
    (nmapLeader "ga" "<Cmd>Git diff --cached<CR>" "Added diff")
    (nmapLeader "gA" "<Cmd>Git diff --cached -- %<CR>" "Added diff buffer")
    (nmapLeader "gc" "<Cmd>Git commit<CR>" "Commit")
    (nmapLeader "gC" "<Cmd>Git commit --amend<CR>" "Commit amend")
    (nmapLeader "gd" "<Cmd>Git diff<CR>" "Diff")
    (nmapLeader "gD" "<Cmd>Git diff -- %<CR>" "Diff buffer")
    (nmapLeader "gg" "<Cmd>lua Config.open_lazygit()<CR>" "Git tab")
    (
      nmapLeader "gl"
        ''<Cmd>Git log --pretty=format:\%h\ \%as\ │\ \%s --topo-order<CR>''
        "Log"
    )
    (
      nmapLeader "gL"
        ''<Cmd>Git log --pretty=format:\%h\ \%as\ │\ \%s --topo-order --follow -- %<CR>''
        "Log buffer"
    )
    (nmapLeader "go" "<Cmd>lua MiniDiff.toggle_overlay()<CR>" "Toggle overlay")
    (nmapLeader "gs" "<Cmd>lua MiniGit.show_at_cursor()<CR>" "Show at cursor")
    (xmapLeader "gs" "<Cmd>lua MiniGit.show_at_cursor()<CR>" "Show at selection")

    # l is for 'Language' =====================================================
    (nmapLeader "la" "<Cmd>lua vim.lsp.buf.code_action()<CR>" "Actions")
    (nmapLeader "ld" "<Cmd>lua vim.diagnostic.open_float()<CR>" "Diagnostic popup")
    (nmapLeader "lf" ''<Cmd>lua require("conform").format()<CR>'' "Format")
    (nmapLeader "li" "<Cmd>lua vim.lsp.buf.implementation()<CR>" "Implementation")
    (nmapLeader "lh" "<Cmd>lua vim.lsp.buf.hover()<CR>" "Hover")
    (nmapLeader "lr" "<Cmd>lua vim.lsp.buf.rename()<CR>" "Rename")
    (nmapLeader "lR" "<Cmd>lua vim.lsp.buf.references()<CR>" "References")
    (nmapLeader "ls" "<Cmd>lua vim.lsp.buf.definition()<CR>" "Source definition")
    (nmapLeader "lt" "<Cmd>lua vim.lsp.buf.type_definition()<CR>" "Type definition")
    (xmapLeader "lf" ''<Cmd>lua require("conform").format()<CR>'' "Format selection")

    # s is for 'Session' ======================================================
    (nmapLeader "sd" ''<Cmd>lua MiniSessions.select("delete")<CR>'' "Delete")
    (nmapLeader "sn" ''<Cmd>lua MiniSessions.write(vim.fn.input("Session name: "))<CR>'' "New")
    (nmapLeader "sr" ''<Cmd>lua MiniSessions.select("read")<CR>'' "Read")
    (
      nmapLeader "sR"
        # Recreate the session in a fresh nvim process (same trick the original used)
        ''<Cmd>lua (function()
          local this_session = vim.v.this_session
          vim.cmd('mksession! Session.vim')
          local after = {
            'vim.cmd.source("Session.vim")',
            'vim.fs.rm("Session.vim")',
            'vim.v.this_session = ' .. vim.inspect(this_session),
            'vim.notify("Restarted")',
          }
          vim.cmd.restart('lua ' .. table.concat(after, ';'))
        end)()<CR>''
        "Restart"
    )
    (nmapLeader "sw" "<Cmd>lua MiniSessions.write()<CR>" "Write current")

    # t is for 'Terminal' =====================================================
    (nmapLeader "tT" "<Cmd>belowright Tnew<CR>" "Terminal (horizontal)")
    (nmapLeader "tt" "<Cmd>vertical Tnew<CR>" "Terminal (vertical)")

    # T is for vim-test ========================================================
    (nmapLeader "TF" "<Cmd>TestFile -strategy=make | copen<CR>" "File (quickfix)")
    (nmapLeader "Tf" "<Cmd>TestFile<CR>" "File")
    (nmapLeader "TL" "<Cmd>TestLast -strategy=make | copen<CR>" "Last (quickfix)")
    (nmapLeader "Tl" "<Cmd>TestLast<CR>" "Last")
    (nmapLeader "TN" "<Cmd>TestNearest -strategy=make | copen<CR>" "Nearest (quickfix)")
    (nmapLeader "Tn" "<Cmd>TestNearest<CR>" "Nearest")
    (nmapLeader "TS" "<Cmd>TestSuite -strategy=make | copen<CR>" "Suite (quickfix)")
    (nmapLeader "Ts" "<Cmd>TestSuite<CR>" "Suite")

    # v is for 'Visits' =======================================================
    (
      nmapLeader "vc"
        ''<Cmd>lua MiniExtra.pickers.visit_paths({ cwd = "", filter = "core", sort = MiniVisits.gen_sort.default({ recency_weight = 1 }) }, { source = { name = "Core visits (all)" } })<CR>''
        "Core visits (all)"
    )
    (
      nmapLeader "vC"
        ''<Cmd>lua MiniExtra.pickers.visit_paths({ filter = "core", sort = MiniVisits.gen_sort.default({ recency_weight = 1 }) }, { source = { name = "Core visits (cwd)" } })<CR>''
        "Core visits (cwd)"
    )
    (nmapLeader "vv" ''<Cmd>lua MiniVisits.add_label("core")<CR>'' ''Add "core" label'')
    (nmapLeader "vV" ''<Cmd>lua MiniVisits.remove_label("core")<CR>'' ''Remove "core" label'')
    (nmapLeader "vl" "<Cmd>lua MiniVisits.add_label()<CR>" "Add label")
    (nmapLeader "vL" "<Cmd>lua MiniVisits.remove_label()<CR>" "Remove label")

    # mini.files (from plugins/mini.nix originally, kept here with the rest of the keymaps)
    {
      mode = "n";
      key = "\\";
      action.__raw = ''
        function()
          local buf_name = vim.api.nvim_buf_get_name(0)
          local path = vim.fn.filereadable(buf_name) == 1 and buf_name or vim.fn.getcwd()
          if not MiniFiles.close() then
            MiniFiles.open(path)
            MiniFiles.reveal_cwd()
          end
        end
      '';
      options.desc = "Toggle mini.files";
    }

    {
      mode = "n";
      key = ",";
      action = ''<Cmd>Pick buf_lines scope="current" preserve_order=true<CR>'';
      options.nowait = true;
    }
    {
      mode = "n";
      key = "<leader>ff";
      action.__raw = "function() require('mini.pick').builtin.files() end";
      options.desc = "Find Files";
    }
    {
      mode = "n";
      key = "<leader>fg";
      action.__raw = "function() require('mini.pick').builtin.grep_live() end";
      options.desc = "Live Grep";
    }
    {
      mode = "n";
      key = "<leader>fb";
      action = "<Cmd>Pick buffers<CR>";
      options.desc = "Find Buffers";
    }
  ];
}
