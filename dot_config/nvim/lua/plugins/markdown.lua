-- Markdown: nicer in-buffer rendering, diagrams/images drawn inline, and a browser preview.
--
--   render-markdown.nvim  headings, code blocks, tables, callouts drawn in the buffer
--   snacks.nvim (image)   ```mermaid blocks and ![images](...) shown as real pictures
--                         (Ghostty's kitty graphics protocol, through tmux passthrough).
--                         Mermaid needs `mmdc`:  sudo pacman -S mermaid-cli
--   markdown-preview.nvim full GitHub-style preview in the browser, live-synced scrolling
--
-- Keys (markdown buffers): <leader>mr toggle rendering, <leader>mp browser preview,
--                          <leader>mi show the diagram/image under the cursor in a float
return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>mr", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "markdown toggle rendering" },
    },
    opts = {
      -- show raw markdown only on the cursor line, rendered everywhere else
      anti_conceal = { enabled = true },
      heading = {
        sign = false,
        position = "inline", -- icon in place of the #'s, text not shifted
        icons = { "󰉫 ", "󰉬 ", "󰉭 ", "󰉮 ", "󰉯 ", "󰉰 " },
        width = "block", -- background only behind the heading text
        left_pad = 1,
        right_pad = 2,
        border = { true, true, false }, -- thin bar above/below H1 and H2
        border_virtual = true,
      },
      code = {
        sign = false,
        style = "full",
        width = "block",
        min_width = 60,
        left_pad = 2,
        right_pad = 2,
        border = "thin", -- ▄ / ▀ edges so blocks read as cards
        language_pad = 1,
        disable_background = { "diff" },
        inline_pad = 1,
      },
      pipe_table = {
        preset = "round",
        cell = "padded",
        alignment_indicator = "┅",
      },
      bullet = { icons = { "●", "○", "◆", "◇" } },
      checkbox = {
        unchecked = { icon = "󰄱 " },
        checked = { icon = "󰄵 ", scope_highlight = "@markup.strikethrough" },
        custom = {
          todo = { raw = "[-]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo" },
        },
      },
      quote = { repeat_linebreak = true },
      dash = { width = 80 },
      link = {
        custom = {
          github = { pattern = "github%.com", icon = " " },
          python = { pattern = "%.py$", icon = "󰌠 " },
        },
      },
      -- wrapped lines keep the quote/callout bar
      win_options = {
        showbreak = { default = "", rendered = "  " },
        breakindent = { default = false, rendered = true },
        breakindentopt = { default = "", rendered = "" },
      },
    },
  },

  -- Only the image module is enabled; the rest of snacks stays off.
  {
    "folke/snacks.nvim",
    lazy = false, -- image support has to hook in before the first markdown buffer opens
    priority = 1000,
    keys = {
      {
        "<leader>mi",
        function()
          Snacks.image.hover()
        end,
        ft = "markdown",
        desc = "markdown show image/diagram under cursor",
      },
    },
    opts = {
      image = {
        enabled = true,
        doc = {
          enabled = true,
          inline = true, -- draw diagrams/images in place of their source
          float = true, -- when inline isn't possible, show on cursor hover
          max_width = 100,
          max_height = 40,
          -- keep the mermaid source hidden only while the cursor is elsewhere
          conceal = function(lang, type)
            return type == "math" or lang == "mermaid"
          end,
        },
      },
    },
  },

  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreview", "MarkdownPreviewStop", "MarkdownPreviewToggle" },
    ft = { "markdown" },
    -- npm rewrites the tracked app/yarn.lock; restore it so :Lazy update is not blocked
    build = "cd app && npm install && git checkout -- yarn.lock",
    keys = {
      { "<leader>mp", "<cmd>MarkdownPreviewToggle<cr>", ft = "markdown", desc = "markdown browser preview" },
    },
    init = function()
      vim.g.mkdp_filetypes = { "markdown" }
      vim.g.mkdp_theme = "dark"
      vim.g.mkdp_auto_close = 1
      vim.g.mkdp_echo_preview_url = 1
    end,
  },
}
