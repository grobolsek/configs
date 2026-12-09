-- Autocommands (run code on events, e.g. on save or when opening a filetype).
-- See :help autocmd. Add yours with vim.api.nvim_create_autocmd(...).
require "nvchad.autocmds"

-- Neovim 0.12's built-in OSC 133 prompt-mark handler (in vim/_core/defaults)
-- errors with "Invalid 'line': out of range" when a :terminal shell (fish)
-- reports a prompt on a row the buffer doesn't have yet (after clear/resize).
-- Swap it for the same handler with a range check. Remove once fixed upstream.
for _, au in ipairs(vim.api.nvim_get_autocmds { event = "TermRequest" }) do
  if au.desc == "Mark shell prompts indicated by OSC 133 sequences for navigation" then
    vim.api.nvim_del_autocmd(au.id)
    vim.api.nvim_create_autocmd("TermRequest", {
      group = au.group,
      desc = au.desc,
      callback = function(ev)
        if not ev.data.sequence:match "^\027]133;A" then return end
        local lnum = ev.data.cursor[1]
        if lnum >= 1 and lnum <= vim.api.nvim_buf_line_count(ev.buf) then
          local ns = vim.api.nvim_create_namespace "nvim.terminal.prompt"
          vim.api.nvim_buf_set_extmark(ev.buf, ns, lnum - 1, 0, { right_gravity = false })
        end
      end,
    })
  end
end
