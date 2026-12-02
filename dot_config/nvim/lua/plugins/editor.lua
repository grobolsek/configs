-- General editing helpers.
return {
  -- Project-wide list of diagnostics, references, etc. (:Trouble diagnostics)
  {
    "folke/trouble.nvim",
    cmd = "Trouble",
    opts = {},
  },

  -- Markdown rendering/preview plugins are in lua/plugins/markdown.lua

  -- Session saving (:Obsession), pairs with tmux-resurrect
  {
    "tpope/vim-obsession",
    cmd = "Obsession",
  },
}
