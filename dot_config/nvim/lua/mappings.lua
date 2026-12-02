-- General keymaps. NvChad's defaults load first (list them with <leader>ch).
require "nvchad.mappings"

-- Plugin-specific keymaps live in their plugin spec (`keys = { ... }`) under lua/plugins/.
-- Only general and NvChad-overriding keymaps belong here.

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

map("n", "<leader>cs", function()
  vim.cmd("edit " .. vim.fn.stdpath "config" .. "/cheatsheet.md")
end, { desc = "Open vim cheatsheet" })

-- Diagnostics in Telescope (NvChad has no default mapping for these).
map("n", "<leader>fd", "<cmd>Telescope diagnostics bufnr=0<cr>", { desc = "telescope diagnostics (buffer)" })
map("n", "<leader>fD", "<cmd>Telescope diagnostics<cr>", { desc = "telescope diagnostics (workspace)" })

-- Quick fix menu, like <C-.> in VS Code (same as Neovim's built-in `gra`).
-- Rust buffers override this with rustaceanvim's version (after/ftplugin/rust.lua).
map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, { desc = "LSP code action" })

-- Lazygit in a large floating terminal that closes when lazygit quits.
-- The rest of the <leader>g git keymaps are in lua/plugins/git.lua.
map("n", "<leader>gg", function()
  local root = vim.fs.root(0, ".git")
  if not root then
    vim.notify("Not inside a git repository", vim.log.levels.WARN)
    return
  end

  local width, height = math.floor(vim.o.columns * 0.9), math.floor(vim.o.lines * 0.9)
  local buf = vim.api.nvim_create_buf(false, true)
  local win = vim.api.nvim_open_win(buf, true, {
    relative = "editor",
    width = width,
    height = height,
    col = math.floor((vim.o.columns - width) / 2),
    row = math.floor((vim.o.lines - height) / 2) - 1,
    border = "single",
  })

  vim.fn.jobstart({ "lazygit" }, {
    term = true,
    cwd = root,
    on_exit = function()
      if vim.api.nvim_win_is_valid(win) then
        vim.api.nvim_win_close(win, true)
      end
      if vim.api.nvim_buf_is_valid(buf) then
        vim.api.nvim_buf_delete(buf, { force = true })
      end
      vim.cmd.checktime() -- reload files lazygit changed (checkout, pull, ...)
    end,
  })
  vim.cmd.startinsert()
end, { desc = "git lazygit" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- Tmux-aware window navigation.
-- Kept here (not in the plugin spec) because these must run after nvchad.mappings,
-- which binds <C-hjkl> to plain window movement.
map("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Window: left (tmux-aware)" })
map("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Window: down (tmux-aware)" })
map("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Window: up (tmux-aware)" })
map("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "Window: right (tmux-aware)" })
map("n", "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", { desc = "Window: previous (tmux-aware)" })
