{ ... }:
let
  # Which theme nvim loads: "gruvbox" or "kanagawa". Both are nixvim's own
  # colorscheme modules; only the chosen one is installed and applied.
  theme = "gruvbox";
in
{
  # Theme choice is the `theme` switch above; no module needed since nothing
  # else in the repo reads it. (`cyberdream.nvim` from the original config
  # was never activated and was dropped.)
  #
  # Layering, bottom to top:
  #   1. The chosen `theme` (the only one — stylix's nixvim target is off, it painted
  #      a base16 gruvbox underneath whose leftovers showed as bg patches)
  #   2. transparent.nvim strips backgrounds. It re-runs itself after
  #      VimEnter/ColorScheme/FileType (and again at 0.5/1/3/5s), so it is
  #      effectively always last for the groups it owns.
  #   3. Custom accents below, re-applied on every ColorScheme — toggling
  #      transparency reloads the colorscheme, which used to wipe them.
  hm.stylix.targets.nixvim.enable = false;

  hm.programs.nixvim = {
    colorschemes.kanagawa = {
      enable = theme == "kanagawa";
      settings.theme = "wave";
    };

    colorschemes.gruvbox = {
      enable = theme == "gruvbox";

      settings = {
        terminal_colors = true;
        # Off on purpose: transparent.nvim (below) does this for any theme,
        # covers plugin floats/gutter this misses, and keeps :TransparentToggle.
        transparent_mode = false;
        contrast = "hard"; # Options: "hard", "medium", "soft"
        dim_inactive = false;
        # Top-level keys in gruvbox.nvim (a `styles` wrapper is silently ignored)
        italic = {
          strings = true;
          comments = true;
          operators = false;
          folds = true;
        };
        bold = true;
      };
    };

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
          "PmenuSbar"
          # Gutter: signs/folds/relative numbers painted a strip beside the text
          "LineNrAbove"
          "LineNrBelow"
          "FoldColumn"
          "Folded"
          "DiagnosticSignError"
          "DiagnosticSignWarn"
          "DiagnosticSignInfo"
          "DiagnosticSignHint"
          "MiniDiffSignAdd"
          "MiniDiffSignChange"
          "MiniDiffSignDelete"
          # Float titles/prompts: dark blocks sitting on transparent borders
          "FloatTitle"
          "FloatFooter"
          "MiniFilesTitle"
          "MiniFilesTitleFocused"
          "MiniNotifyTitle"
          "MiniClueTitle"
          "MiniPickBorderText"
          "MiniPickPrompt"
          "MiniPickPromptCaret"
          "MiniPickPromptPrefix"
          "MsgSeparator"
          "TabLine"
          "TabLineFill"
          "TreesitterContext"
        ];
        exclude_groups = [
          "MiniPickTargetLine"
          "MiniPickMatchCurrent"
        ];
      };
    };

    extraConfigLua = ''
      -- Always on, declaratively. transparent.nvim otherwise remembers the
      -- last :TransparentToggle in stdpath('data')/transparent_cache, so a
      -- fresh machine started opaque. Toggling still works per session.
      vim.g.transparent_enabled = true

      -- Custom accents (originally scattered across init.lua/mini.lua). The
      -- accent is gruvbox's bright orange (#fe8019): completion border,
      -- mini.files/mini.pick current line, and the statusline's Normal badge
      -- (statusline.nix). fg-only where possible, so transparency is kept.
      local function custom_highlights()
        local set = vim.api.nvim_set_hl

        -- The original set MiniPickTargetLine in three places; this
        -- fg=#FFA066 bold+underline version is the one that won on screen.
        set(0, 'MiniPickTargetLine', { fg = '#FFA066', bold = true, underline = true, force = true })

        -- Sharp orange border for completion
        set(0, 'PmenuBorder', { fg = '#fe8019', bg = 'NONE' })
        set(0, 'PmenuSel', { bg = '#2D2D2D', fg = 'NONE' })
        set(0, 'PmenuExtra', { bg = 'NONE' })
        set(0, 'PmenuKind', { bg = 'NONE', italic = true })

        -- Current item in mini.pick / mini.files. Otherwise they link to
        -- CursorLine, whose dark bg is near-invisible when transparent.
        set(0, 'MiniPickMatchCurrent', { fg = '#fe8019', bold = true, bg = 'NONE', force = true })
        set(0, 'MiniFilesCursorLine', { fg = '#fe8019', bold = true, bg = 'NONE', force = true })
      end
      custom_highlights()
      vim.api.nvim_create_autocmd('ColorScheme', {
        group = vim.api.nvim_create_augroup('custom-highlights', { clear = true }),
        desc = 'Re-apply accent highlights after any colorscheme (re)load',
        callback = custom_highlights,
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
