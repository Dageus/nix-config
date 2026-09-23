{ ... }:
{
  # Both of these have real callback logic (the LSP one branches on server
  # name and sets buffer-local keymaps), so they're ported as plain Lua
  # rather than forced into a declarative shape.
  hm.programs.nixvim.extraConfigLua = ''
    vim.api.nvim_create_autocmd('TextYankPost', {
      desc = 'Highlight when yanking (copying) text',
      group = vim.api.nvim_create_augroup('custom-highlight-yank', { clear = true }),
      callback = function() vim.hl.on_yank() end,
    })

    vim.diagnostic.config({
      update_in_insert = false,
      -- Full diagnostic message inline under the cursor line only, instead
      -- of virtual_text on every line — quieter, and needs no new plugin.
      virtual_lines = { current_line = true },
    })

    vim.api.nvim_create_autocmd('LspAttach', {
      callback = function(event)
        local opts = { buffer = event.buf }
        local client = vim.lsp.get_client_by_id(event.data.client_id)

        -- Specifically target the Solidity LSP to fix highlighting
        if client and client.name == 'solidity_ls_nomicfoundation' then
          client.server_capabilities.semanticTokensProvider = nil
        end

        -- Inlay hints (parameter names, inferred types) where the server supports them
        if client and client:supports_method('textDocument/inlayHint') then
          vim.lsp.inlay_hint.enable(true, { bufnr = event.buf })
        end

        vim.keymap.set('n', 'gd', vim.lsp.buf.definition, opts)
        vim.keymap.set('n', 'gr', vim.lsp.buf.references, opts)
        vim.keymap.set('n', 'K', vim.lsp.buf.hover, opts)
        vim.keymap.set(
          'n',
          '<leader>cr',
          vim.lsp.buf.rename,
          { buffer = event.buf, desc = 'LSP: [C]ode [R]ename' }
        )
        vim.keymap.set('n', '<leader>lI', function()
          local enabled = vim.lsp.inlay_hint.is_enabled({ bufnr = event.buf })
          vim.lsp.inlay_hint.enable(not enabled, { bufnr = event.buf })
        end, { buffer = event.buf, desc = 'Toggle inlay hints' })
      end,
    })
  '';
}
