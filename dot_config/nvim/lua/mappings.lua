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

-- Terminal splits (overrides NvChad's <leader>h/v and <A-h>/<A-v>). NvChad splits
-- whatever window has focus, so from nvim-tree the terminal ended up squeezed
-- inside the explorer. Jump to a main editing window first.
local function focus_main_win()
  if vim.bo.filetype ~= "NvimTree" then
    return
  end
  for _, win in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
    local buf = vim.api.nvim_win_get_buf(win)
    if vim.api.nvim_win_get_config(win).relative == "" and vim.bo[buf].filetype ~= "NvimTree" then
      vim.api.nvim_set_current_win(win)
      return
    end
  end
end

map("n", "<leader>h", function()
  focus_main_win()
  require("nvchad.term").new { pos = "sp" }
  -- <Esc> leaves terminal mode, only in this terminal (buffer-local), so Esc still
  -- reaches programs like Claude Code or lazygit in other terminals.
  map("t", "<Esc>", "<C-\\><C-n>", { buffer = 0, desc = "terminal exit terminal mode" })
end, { desc = "terminal new horizontal term" })

map("n", "<leader>v", function()
  focus_main_win()
  require("nvchad.term").new { pos = "vsp" }
end, { desc = "terminal new vertical term" })

map({ "n", "t" }, "<A-h>", function()
  focus_main_win()
  require("nvchad.term").toggle { pos = "sp", id = "htoggleTerm" }
end, { desc = "terminal toggleable horizontal term" })

map({ "n", "t" }, "<A-v>", function()
  focus_main_win()
  require("nvchad.term").toggle { pos = "vsp", id = "vtoggleTerm" }
end, { desc = "terminal toggleable vertical term" })

-- map({ "n", "i", "v" }, "<C-s>", "<cmd> w <cr>")

-- Tmux-aware window navigation.
-- Kept here (not in the plugin spec) because these must run after nvchad.mappings,
-- which binds <C-hjkl> to plain window movement.
map("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Window: left (tmux-aware)" })
map("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Window: down (tmux-aware)" })
map("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Window: up (tmux-aware)" })
map("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "Window: right (tmux-aware)" })
map("n", "<C-\\>", "<cmd>TmuxNavigatePrevious<cr>", { desc = "Window: previous (tmux-aware)" })
