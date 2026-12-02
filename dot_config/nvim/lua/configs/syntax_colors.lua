-- =============================================================================
-- Syntax colors for the "noctalia" theme, modelled on PyCharm / RustRover.
--
-- Noctalia derives its palette from the wallpaper, which gives only about three
-- hues. That is fine for the UI (background, statusline, popups) but makes code
-- look flat, so the code colors are fixed here instead. The theme file
-- (lua/themes/noctalia.lua, generated from ~/.config/noctalia/templates/nvchad/)
-- calls this module with the theme table.
--
-- After editing this file, rebuild NvChad's highlight cache and restart nvim:
--   :lua require("base46").load_all_highlights()
--
-- To see which group colors the thing under the cursor, run :Inspect
-- =============================================================================

local palettes = {
  dark = {
    keyword = "#cf8e6d", -- def, class, if, return, fn, let, None, True
    string = "#6aab73",
    number = "#2aacb8",
    doc = "#5f826b", -- docstrings and /// doc comments
    func = "#56a8f5", -- function names where they are defined, Rust macros
    decorator = "#b3ae60", -- @decorators, #[attributes]
    self = "#94558d", -- Python self / cls
    builtin = "#8888c6", -- print, len, int, str, ...
    field = "#c77dbb", -- attributes, struct fields, constants, enum variants
    kwarg = "#aa4926", -- the name in name=value call arguments
    dunder = "#b200b2", -- def __init__, def __repr__, ...
    generic = "#20999d", -- lifetimes and type parameters
    tag = "#d5b778", -- HTML tags
  },
  light = {
    keyword = "#0033b3",
    string = "#067d17",
    number = "#1750eb",
    doc = "#8c8c8c",
    func = "#00627a",
    decorator = "#9e880d",
    self = "#94558d",
    builtin = "#000080",
    field = "#871094",
    kwarg = "#660099",
    dunder = "#b200b2",
    generic = "#007e8a",
    tag = "#0033b3",
  },
}

---@param theme table the base46 theme table (base_30, base_16, type)
return function(theme)
  local c = palettes[theme.type] or palettes.dark
  local text = theme.base_16.base05 -- plain identifiers keep the Noctalia text color

  -- base16 slots that NvChad uses for code. Languages without specific rules
  -- below still get distinct colors from these.
  theme.base_16.base08 = c.field
  theme.base_16.base09 = c.number
  theme.base_16.base0A = c.tag
  theme.base_16.base0B = c.string
  theme.base_16.base0C = c.generic
  theme.base_16.base0D = c.func
  theme.base_16.base0E = c.keyword

  local keyword = { fg = c.keyword }
  local plain = { fg = text }
  local field = { fg = c.field }
  local constant = { fg = c.field, italic = true }
  local doc = { fg = c.doc, italic = true }

  theme.polish_hl = {
    -- Vim's regex highlighting: files without a treesitter parser.
    syntax = {
      Boolean = keyword,
      Character = { fg = c.string },
      Constant = field,
      Identifier = plain,
      Include = keyword,
      PreProc = keyword,
      Repeat = keyword,
      Statement = keyword,
      StorageClass = keyword,
      Structure = keyword,
      Typedef = keyword,
    },

    treesitter = {
      -- Keywords
      ["@keyword.exception"] = keyword,
      ["@keyword.repeat"] = keyword,
      ["@keyword.storage"] = keyword,
      ["@keyword.directive"] = keyword,
      ["@boolean"] = keyword,
      ["@constant.builtin"] = keyword, -- None, __name__

      -- Names. Like PyCharm: variables, parameters, calls and class names are plain.
      ["@variable.parameter"] = plain,
      ["@variable.parameter.keyword"] = { fg = c.kwarg }, -- after/queries/python/highlights.scm
      ["@variable.builtin"] = { fg = c.self },
      ["@variable.builtin.rust"] = keyword, -- Rust's self is a keyword
      ["@variable.member"] = field,
      ["@property"] = field,
      ["@module"] = plain,
      ["@constant"] = constant,
      ["@constructor"] = plain,
      ["@type"] = plain,
      ["@type.builtin"] = keyword, -- i32, bool, int in most languages
      ["@type.builtin.python"] = { fg = c.builtin },
      ["@label"] = { fg = c.generic }, -- Rust lifetimes

      -- Functions: blue where defined, plain where called.
      ["@function.call"] = plain,
      ["@function.method.call"] = plain,
      ["@function.builtin"] = { fg = c.builtin },
      ["@function.macro"] = { fg = c.func },
      ["@function.special"] = { fg = c.dunder }, -- after/queries/python/highlights.scm
      ["@attribute"] = { fg = c.decorator },
      ["@attribute.builtin"] = { fg = c.decorator },

      -- Literals and comments
      ["@character"] = { fg = c.string },
      ["@string.escape"] = keyword,
      ["@string.documentation"] = doc,
      ["@comment.documentation"] = doc,

      -- LSP semantic tokens. Of the servers here only rust-analyzer sends them
      -- (NvChad switches them off for the rest), and they draw over treesitter.
      ["@lsp.type.variable"] = plain,
      ["@lsp.type.parameter"] = plain,
      ["@lsp.type.namespace"] = plain,
      ["@lsp.type.class"] = plain,
      ["@lsp.type.struct"] = plain,
      ["@lsp.type.enum"] = plain,
      ["@lsp.type.union"] = plain,
      ["@lsp.type.interface"] = plain, -- traits
      ["@lsp.type.type"] = plain,
      ["@lsp.type.typeAlias"] = plain,
      ["@lsp.type.builtinType"] = keyword,
      ["@lsp.type.selfKeyword"] = keyword,
      ["@lsp.type.selfTypeKeyword"] = keyword,
      ["@lsp.type.typeParameter"] = { fg = c.generic },
      ["@lsp.type.constParameter"] = { fg = c.generic },
      ["@lsp.type.lifetime"] = { fg = c.generic },
      ["@lsp.type.label"] = { fg = c.generic },
      ["@lsp.type.property"] = field,
      ["@lsp.type.enumMember"] = constant,
      ["@lsp.type.const"] = constant,
      ["@lsp.type.static"] = constant,
      ["@lsp.type.function"] = plain,
      ["@lsp.type.method"] = plain,
      ["@lsp.typemod.function.declaration"] = { fg = c.func },
      ["@lsp.typemod.method.declaration"] = { fg = c.func },
      ["@lsp.type.macro"] = { fg = c.func },
      ["@lsp.type.decorator"] = { fg = c.decorator },
      ["@lsp.type.derive"] = { fg = c.decorator },
      ["@lsp.type.deriveHelper"] = { fg = c.decorator },
      ["@lsp.type.builtinAttribute"] = { fg = c.decorator },
      ["@lsp.type.attributeBracket"] = { fg = c.decorator },
      ["@lsp.type.escapeSequence"] = keyword,
      ["@lsp.type.formatSpecifier"] = keyword, -- the {} in format strings
      ["@lsp.typemod.comment.documentation"] = doc,
      ["@lsp.mod.mutable"] = { underline = true }, -- `let mut` bindings, as in RustRover
    },
  }
end
