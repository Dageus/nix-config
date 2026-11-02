{ pkgs, ... }:
{
  # Formatter binaries (prettier, stylua, ruff, nixfmt) are installed in
  # ../default.nix. NOTE: the `r = [ "air" ]` formatter from the original is
  # ported as-is, but no `air` package is installed anywhere in this repo —
  # if you actually format R files, that formatter will silently fail until
  # it's added.
  hm.programs.nixvim.plugins.conform-nvim = {
    enable = true;
    settings = {
      default_format_opts.lsp_format = "fallback";
      formatters_by_ft = {
        javascript = [ "prettier" ];
        typescript = [ "prettier" ];
        json = [ "prettier" ];
        html = [ "prettier" ];
        lua = [ "stylua" ];
        python = [
          "ruff_fix"
          "ruff_format"
        ];
        r = [ "air" ];
        nix = [ "nixfmt" ];
        rust = [ "rustfmt" ];
      };
    };
  };

  hm.programs.nixvim = {
    extraPlugins = [ pkgs.vimPlugins.markdown-preview-nvim ];

    # <leader>lf (format) is already bound in core/keymaps.nix.

    extraConfigLua = ''
      -- Do not close the preview tab when switching to other buffers
      vim.g.mkdp_auto_close = 0
    '';
  };
}
