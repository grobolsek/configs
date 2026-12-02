-- Git. Everything lives under <leader>g (lazygit's <leader>gg is in lua/mappings.lua).
return {
  -- Signs in the gutter plus hunk actions. These keymaps only exist in buffers
  -- that belong to a git repo, which is why they are set in on_attach.
  {
    "lewis6991/gitsigns.nvim",
    opts = function(_, opts)
      opts.on_attach = function(bufnr)
        local gs = require "gitsigns"

        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = "git " .. desc })
        end

        -- the lines covered by the visual selection
        local function selection()
          return { vim.fn.line ".", vim.fn.line "v" }
        end

        -- Jump between changes (falls back to the built-in ]c / [c in diff mode).
        map("n", "]h", function()
          if vim.wo.diff then
            vim.cmd.normal { "]c", bang = true }
          else
            gs.nav_hunk "next"
          end
        end, "next hunk")
        map("n", "[h", function()
          if vim.wo.diff then
            vim.cmd.normal { "[c", bang = true }
          else
            gs.nav_hunk "prev"
          end
        end, "previous hunk")

        -- Hunks. Staging an already staged hunk unstages it.
        map("n", "<leader>gs", gs.stage_hunk, "stage / unstage hunk")
        map("n", "<leader>gr", gs.reset_hunk, "reset hunk")
        map("x", "<leader>gs", function()
          gs.stage_hunk(selection())
        end, "stage selected lines")
        map("x", "<leader>gr", function()
          gs.reset_hunk(selection())
        end, "reset selected lines")
        map("n", "<leader>gp", gs.preview_hunk, "preview hunk")
        map({ "o", "x" }, "ih", gs.select_hunk, "inner hunk")

        -- Whole file.
        map("n", "<leader>gS", gs.stage_buffer, "stage file")
        map("n", "<leader>gR", gs.reset_buffer, "reset file (discard changes)")
        map("n", "<leader>gd", gs.diffthis, "diff file against index")
        map("n", "<leader>gD", function()
          gs.diffthis "~"
        end, "diff file against last commit")

        -- Blame.
        map("n", "<leader>gl", function()
          gs.blame_line { full = true }
        end, "blame line")
        map("n", "<leader>gL", gs.toggle_current_line_blame, "toggle inline blame")
        map("n", "<leader>gB", gs.blame, "blame file")
      end
      return opts
    end,
  },

  -- Repo-wide pickers. (<leader>gt = git status is an NvChad default.)
  {
    "nvim-telescope/telescope.nvim",
    keys = {
      { "<leader>gc", "<cmd>Telescope git_commits<cr>", desc = "git commits" },
      { "<leader>gC", "<cmd>Telescope git_bcommits<cr>", desc = "git commits (this file)" },
      { "<leader>gb", "<cmd>Telescope git_branches<cr>", desc = "git branches" },
      { "<leader>gz", "<cmd>Telescope git_stash<cr>", desc = "git stash" },
    },
  },

  -- Label the group in the which-key popup.
  {
    "folke/which-key.nvim",
    opts = { spec = { { "<leader>g", group = "git" } } },
  },
}
