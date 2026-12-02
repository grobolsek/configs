# Neovim cheatsheet

Leader is `<Space>`. `<leader>ch` shows every mapping (NvChad's searchable list).

## Custom keymaps

| Keys | Mode | Action |
| --- | --- | --- |
| `;` | n | Enter command mode |
| `jk` | i | Escape |
| `<leader>cs` | n | Open this cheatsheet |
| `<leader>ca` / `gra` | n, v | Code action (quick fix) on the cursor / selection |
| `]d` / `[d` | n | Next / previous diagnostic |
| `<C-h/j/k/l>` | n | Move between splits **and** tmux panes |
| `<C-\>` | n | Previous split / tmux pane |

## Git (`<leader>g`)

| Keys | Action |
| --- | --- |
| `<leader>gg` | Lazygit (floating) |
| `<leader>gt` | Changed files (git status) |
| `<leader>gc` / `<leader>gC` | Commits: repo / this file |
| `<leader>gb` | Branches (`<CR>` checks out) |
| `<leader>gz` | Stashes (`<CR>` applies) |
| `]h` / `[h` | Next / previous hunk |
| `<leader>gp` | Preview hunk |
| `<leader>gs` | Stage hunk (again to unstage); in visual mode, the selected lines |
| `<leader>gr` | Reset hunk; in visual mode, the selected lines |
| `<leader>gS` / `<leader>gR` | Stage / reset the whole file |
| `<leader>gd` / `<leader>gD` | Diff file against index / last commit |
| `<leader>gl` / `<leader>gL` | Blame line (popup) / toggle inline blame |
| `<leader>gB` | Blame whole file |
| `ih` | Text object: the hunk (`vih`, `dih`) |

## Claude Code

| Keys | Action |
| --- | --- |
| `<leader>cc` / `<C-,>` | Toggle Claude (split on the right); `<C-,>` also hides it from inside |
| `<leader>cC` | Continue the last conversation |
| `<leader>cR` | Resume: pick a past conversation |
| `<leader>cV` | Verbose mode |
| `<C-h/j/k/l>` | Leave the Claude terminal for a split / tmux pane |
| `<C-f>` / `<C-b>` | Page down / up through Claude's output |
| `<C-x>` | Terminal → normal mode (scroll, yank); `i` to type again |

Hiding keeps the session running. Files Claude edits reload automatically.

## Debugging (DAP)

| Keys | Action |
| --- | --- |
| `<leader>db` | Toggle breakpoint |
| `<leader>dc` | Continue / start |
| `<leader>do` | Step over |
| `<leader>di` | Step into |
| `<leader>dO` | Step out |
| `<leader>dt` | Terminate |
| `<leader>du` | Toggle debug UI |

- Python / JS / TS: `<leader>dc` → "Launch current file" (or attach to a running process).
- Java: `<leader>dc` → a main class, or "Attach to JVM (port 5005)".
- Rust: `<leader>rd` → pick a binary or test.

## Rust (Rust files only)

| Keys | Action |
| --- | --- |
| `K` | Hover with actions |
| `<leader>ca` | Code action |
| `<leader>rr` / `<leader>rt` | Runnables / testables |
| `<leader>rd` | Debuggables |
| `<leader>re` | Explain error |
| `<leader>rc` | Open Cargo.toml |

## NvChad defaults worth remembering

| Keys | Action |
| --- | --- |
| `<C-n>` | Toggle file tree |
| `<leader>ff` / `<leader>fw` | Find files / live grep |
| `<leader>fb` | Find buffers |
| `<leader>fm` | Format file |
| `<Tab>` / `<S-Tab>` | Next / previous buffer |
| `<leader>x` | Close buffer |
| `<leader>/` | Toggle comment |
| `gd` / `gr` / `K` | Definition / references / hover |
| `<leader>ra` | LSP rename |
| `<leader>th` | Theme picker |

## Commands

| Command | Action |
| --- | --- |
| `:Trouble diagnostics` | Project diagnostics list |
| `:Obsession` | Start/stop recording a session |
| `:Mason` | Install LSP servers, formatters, debuggers |
| `:Lazy` | Manage plugins |

## Markdown (lua/plugins/markdown.lua)

| Keys | Action |
| --- | --- |
| `<leader>mr` | Toggle in-buffer rendering (raw markdown ↔ rendered) |
| `<leader>mp` | Live preview in the browser (mermaid, math, GitHub styling) |
| `<leader>mi` | Show the diagram / image under the cursor in a float |

` ```mermaid ` blocks and `![alt](path.png)` images render inline as pictures (needs `mmdc`: `sudo pacman -S mermaid-cli`). Move the cursor into a block to edit its source.
