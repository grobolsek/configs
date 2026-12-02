-- AI assistants.
return {
  -- Claude Code CLI in a toggleable terminal split. Files Claude edits are
  -- reloaded automatically while it is open.
  {
    "greggh/claude-code.nvim",
    dependencies = { "nvim-lua/plenary.nvim" }, -- used to find the git root
    cmd = { "ClaudeCode", "ClaudeCodeContinue", "ClaudeCodeResume", "ClaudeCodeVerbose" },
    keys = {
      { "<leader>cc", "<cmd>ClaudeCode<cr>", desc = "claude toggle" },
      { "<leader>cC", "<cmd>ClaudeCodeContinue<cr>", desc = "claude continue last conversation" },
      { "<leader>cR", "<cmd>ClaudeCodeResume<cr>", desc = "claude resume (pick a conversation)" },
      { "<leader>cV", "<cmd>ClaudeCodeVerbose<cr>", desc = "claude verbose" },
      -- needs a terminal that can send <C-,> (ghostty, kitty, foot, ...; tmux: extended-keys on)
      { "<C-,>", "<cmd>ClaudeCode<cr>", desc = "claude toggle" },
    },
    opts = {
      window = {
        position = "botright vsplit", -- full-height split on the right
        split_ratio = 0.4, -- 40% of the screen width
      },
      keymaps = {
        toggle = {
          normal = false, -- set above so lazy.nvim can load the plugin on first press
          terminal = "<C-,>", -- hide Claude again from inside its terminal
          variants = { continue = false, verbose = false },
        },
        window_navigation = false, -- replaced by the tmux-aware version below
        scrolling = true, -- <C-f> / <C-b> page through Claude's output
      },
    },
    config = function(_, opts)
      require("claude-code").setup(opts)

      -- <C-h/j/k/l> out of the Claude terminal, into nvim splits *and* tmux
      -- panes (the plugin's own version only knows about nvim splits). The
      -- plugin names its terminal buffers "claude-code-<project>", which fires
      -- BufFilePost.
      vim.api.nvim_create_autocmd("BufFilePost", {
        group = vim.api.nvim_create_augroup("ClaudeCodeTmuxNavigation", { clear = true }),
        pattern = "claude-code*",
        callback = function(args)
          for key, direction in pairs { h = "Left", j = "Down", k = "Up", l = "Right" } do
            vim.keymap.set(
              "t",
              "<C-" .. key .. ">",
              "<C-\\><C-n><cmd>TmuxNavigate" .. direction .. "<cr>",
              { buffer = args.buf, desc = "Window: " .. direction:lower() .. " (tmux-aware)" }
            )
          end
        end,
      })
    end,
  },
}
