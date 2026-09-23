{ ... }:
{
  hm.programs.nixvim = {
    opts = {
      # General ================================================================
      timeoutlen = 300;
      clipboard = "unnamedplus";
      undofile = true;

      number = true;
      relativenumber = true;
      cursorline = true;
      cursorlineopt = "screenline,number";

      # UI ======================================================================
      showmode = false;

      list = true;
      listchars = {
        tab = "  ";
        trail = "·";
        nbsp = "␣";
      };

      wrap = false; # Don't visually wrap lines
      breakindent = true; # Indent wrapped lines to match line start
      breakindentopt = "list:-1"; # Add padding for lists (if 'wrap' is set)
      scrolloff = 11;
      signcolumn = "yes"; # Always show signcolumn (less flicker)
      splitbelow = true; # Horizontal splits will be below
      splitkeep = "screen"; # Reduce scroll during window split
      splitright = true; # Vertical splits will be to the right
      ignorecase = true;
      termguicolors = true;

      # Folds (default behavior)
      foldenable = false; # Disable folding at startup
      foldlevelstart = 99; # Ensure all folds are opened if folding is turned on later

      # Editing =================================================================
      autoindent = true; # Use auto indent
      expandtab = true; # Convert tabs to spaces
      formatoptions = "rqnl1j"; # Improve comment editing
      incsearch = true; # Show search matches while typing
      infercase = true; # Infer case in built-in completion
      shiftwidth = 2; # Use this number of spaces for indentation
      smartindent = true; # Make indenting smart
      spell = true;
      spelllang = "en,pt";
      spelloptions = "camel"; # Treat camelCase word parts as separate words
      tabstop = 2; # Show tab as this number of spaces
      virtualedit = "block"; # Allow going past end of line in blockwise mode
    };

    # Pieces that don't map onto a plain `opts` value:
    # - `shortmess` needs to *append* flags rather than replace the default.
    # - the root-cd behaviour (cd to the git root on startup).
    # - the nvim-0.12 experimental UI block, guarded exactly like upstream so
    #   it silently no-ops if the packaged neovim isn't that new yet.
    #
    # NOTE: the original config also pointed `dictionary` at
    # `<config>/misc/dict/english.txt`, a file that doesn't actually exist in
    # ~/nvim either — dropped rather than ported as dead config.
    extraConfigLua = ''
      vim.opt.shortmess:append('cIWa')

      -- auto-root: Set CWD to .git root if it exists, otherwise stay in current folder
      local root = vim.fs.root(0, '.git')
      if root then
        vim.cmd.cd(root)
      end

      if vim.fn.has('nvim-0.12') == 1 then
        vim.o.completetimeout = 100
        vim.o.pumborder = 'single'
        pcall(function() require('vim._core.ui2').enable({ enable = true }) end)
      end
    '';
  };
}
