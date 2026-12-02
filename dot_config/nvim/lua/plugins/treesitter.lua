-- Syntax parsers for highlighting, indenting and text objects.
-- Installed automatically on startup; add a language with :TSInstall <lang>
-- or by adding it here. (Requires the `tree-sitter` CLI.)
return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      -- extend NvChad's list (lua, vim, vimdoc, ...) instead of replacing it
      vim.list_extend(opts.ensure_installed, {
        "rust",
        "toml",
        "python",
        "java",
        "javascript",
        "typescript",
        "tsx",
        "json",
        "html",
        "css",
        "markdown",
        "markdown_inline",
        "yaml", -- markdown frontmatter
        "latex", -- $math$ in markdown (rendered as images by snacks)
      })
    end,
    config = function(_, opts)
      require("nvim-treesitter").setup(opts)
      -- Install whatever from the list is missing (does nothing once they are all there).
      -- NvChad's own :TSInstallAll cannot read this list, so without this only
      -- manually installed parsers exist and other languages fall back to regex colors.
      require("nvim-treesitter").install(opts.ensure_installed)
    end,
  },
}
