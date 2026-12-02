;; extends

; The name in `name=value` call arguments gets its own color, as in PyCharm.
; Colored by "@variable.parameter.keyword" in lua/configs/syntax_colors.lua.
(keyword_argument
  name: (identifier) @variable.parameter.keyword)

; Definitions of special methods (__init__, __repr__, ...) stand out, as in PyCharm.
(function_definition
  name: (identifier) @function.special
  (#lua-match? @function.special "^__[%w_]+__$"))
