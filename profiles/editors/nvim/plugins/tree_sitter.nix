{ ... }:
{
  hm.programs.nixvim.plugins.treesitter = {
    enable = true;
    highlight.enable = true;
    indent.enable = true;
    folding.enable = false;
  };

  hm.programs.nixvim.extraConfigLua = ''
    vim.treesitter.language.register('markdown', 'quarto')
    vim.filetype.add({
      extension = {
        qmd = 'quarto',
        Qmd = 'quarto',
        tf = 'terraform',
      },
    })
  '';
}
