{ pkgs, ... }:
{
  # This is the one part of the migration that's a genuine improvement, not
  # just a port: the original used Mason to download LSP server binaries at
  # runtime (imperative, outside Nix's view). nixvim installs each server as
  # a real nix package instead — declarative, reproducible, no Mason at all.
  hm.programs.nixvim.plugins.lsp.servers = {
    clangd.enable = true;
    gopls.enable = true;
    lua_ls.enable = true;
    bashls.enable = true;
    basedpyright.enable = true;
    rust_analyzer = {
      enable = true;
      # rust_analyzer wants cargo/rustc on PATH. Not installing them here —
      # per-project Rust toolchains belong in that project's own flake
      # devShell, not globally in the OS config. rust_analyzer itself still
      # works fine for editing/LSP features without them; only things that
      # need to actually invoke cargo (e.g. build diagnostics) need a
      # project devShell active.
      installCargo = false;
      installRustc = false;
    };
    vtsls.enable = true;
    solidity_ls_nomicfoundation.enable = true;
  };

  # nvim-cmp's setup is almost entirely Lua function values (cmp.mapping.*,
  # bordered windows, PreselectMode), so it's ported as one faithful block
  # rather than fought into nixvim's declarative cmp surface.
  hm.programs.nixvim = {
    extraPlugins = with pkgs.vimPlugins; [
      nvim-cmp
      cmp-nvim-lsp
    ];

    extraConfigLua = ''
      local cmp = require('cmp')
      cmp.setup({
        -- avoid selecting the first item automatically
        preselect = cmp.PreselectMode.None,
        -- no auto-inserting
        completion = {
          completeopt = 'menu,menuone,noinsert',
        },
        mapping = cmp.mapping.preset.insert({
          ['<CR>'] = cmp.mapping.confirm({ select = true }),
          ['<C-Space>'] = cmp.mapping.complete(),
          ['<C-n>'] = cmp.mapping.select_next_item({ behavior = cmp.SelectBehavior.Select }),
          ['<C-p>'] = cmp.mapping.select_prev_item({ behavior = cmp.SelectBehavior.Select }),
          ['<C-b>'] = cmp.mapping.scroll_docs(-4),
          ['<C-f>'] = cmp.mapping.scroll_docs(4),
        }),
        snippet = {
          expand = function(args) vim.snippet.expand(args.body) end,
        },
        sources = { { name = 'nvim_lsp' } },
        performance = {
          max_view_entries = 8,
        },
        window = {
          completion = cmp.config.window.bordered({
            border = 'single',
            winhighlight = 'Normal:Pmenu,FloatBorder:PmenuBorder,CursorLine:PmenuSel,Search:None',
          }),
          documentation = cmp.config.window.bordered({
            border = 'single',
            winhighlight = 'Normal:Pmenu,FloatBorder:PmenuBorder,CursorLine:PmenuSel,Search:None',
          }),
        },
      })

      -- disable nvim's own autocompletion
      vim.o.autocomplete = false

      -- Feed cmp's capabilities into every LSP server nixvim configured above
      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local has_cmp, cmp_lsp = pcall(require, 'cmp_nvim_lsp')
      if has_cmp and type(cmp_lsp.default_capabilities) == 'function' then
        capabilities = vim.tbl_deep_extend('force', capabilities, cmp_lsp.default_capabilities())
      end
      vim.lsp.config('*', { capabilities = capabilities })
    '';
  };
}
