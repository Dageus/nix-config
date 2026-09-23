{ ... }:
{
  # The original imperatively installed only its `Config.languages` list via
  # `:TSUpdate`-on-demand. nixvim builds grammars with nix instead (no
  # runtime install step at all), which is a genuine improvement for a
  # declarative setup — but that means picking specific grammars requires
  # nixvim's `package.builtGrammars.<name>` attrset, and I don't have high
  # enough confidence in every exact grammar name to hand-curate it safely.
  # Left at the default (every grammar nixvim ships) rather than risk an
  # eval error on a mistyped name — bigger closure, zero risk. Say the word
  # if you'd rather trim it to just your language list.
  hm.programs.nixvim.plugins.treesitter = {
    enable = true;
    highlight.enable = true;
    indent.enable = true;
    folding.enable = false; # matches `foldenable = false` in options.nix
  };

  hm.programs.nixvim.extraConfigLua = ''
    -- Quarto: treat .qmd as markdown-flavoured for tree-sitter/filetype purposes
    vim.treesitter.language.register('markdown', 'quarto')
    vim.filetype.add({
      extension = { qmd = 'quarto', Qmd = 'quarto' },
    })
  '';
}
