{ pkgs, config, ... }:
let
  flake = ''(builtins.getFlake "/home/${config.my.user.name}/nix-config")'';
  host = "${flake}.nixosConfigurations.${config.networking.hostName}";
  hmOptions = "${host}.options.home-manager.users.type.getSubOptions [ ]";
in
{
  hm.programs.nixvim.plugins.lsp.enable = true;
  hm.programs.nixvim.plugins.lsp.servers = {
    clangd.enable = true;
    gopls.enable = true;
    lua_ls.enable = true;
    bashls.enable = true;
    basedpyright.enable = true;
    rust_analyzer = {
      enable = true;
      installCargo = false;
      installRustc = false;
    };
    vtsls.enable = true;
    terraformls.enable = true;
    nixd = {
      enable = true;
      settings = {
        nixpkgs.expr = "import ${flake}.inputs.nixpkgs { }";
        formatting.command = [ "nixfmt" ];
        options = {
          nixos.expr = ''builtins.removeAttrs ${host}.options [ "hm" ]'';
          hm-alias.expr = "{ hm = ${hmOptions}; }";
          home-manager.expr = hmOptions;
        };
      };
    };
    solidity_ls_nomicfoundation = {
      enable = true;
      package = null;
    };
  };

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

      vim.o.autocomplete = false

      local capabilities = vim.lsp.protocol.make_client_capabilities()
      local has_cmp, cmp_lsp = pcall(require, 'cmp_nvim_lsp')
      if has_cmp and type(cmp_lsp.default_capabilities) == 'function' then
        capabilities = vim.tbl_deep_extend('force', capabilities, cmp_lsp.default_capabilities())
      end
      vim.lsp.config('*', { capabilities = capabilities })
    '';
  };
}
