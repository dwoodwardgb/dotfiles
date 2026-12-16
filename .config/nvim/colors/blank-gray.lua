-- Name:        blank-gray
-- Description: Same as `blank`, but keeps the stock default theme's gray
--              backgrounds. Neovim's stock default theme, with a handful of changes:
--                light blue  visual selection
--                gray        keywords, comments
--                blue        numbers
--                plain       JSX/HTML tag delimiters
--                underlined  function-scoped variables
--                dull blue   todo-comments `info` keywords (NOTE, PERF, TEST)
--              Everything else (chrome, diffs, search, strings, functions,
--              fields, ...) is inherited from the default theme.

-- `highlight clear` resets every group to the built-in defaults, which are the
-- stock default theme's colors.
vim.cmd.highlight 'clear'
vim.g.colors_name = 'blank-gray'

local light = vim.o.background == 'light'

local fg = vim.api.nvim_get_hl(0, { name = 'Normal' }).fg

-- Stock Neovim blue (dark variant on light, light variant on dark).
local blue = light and '#004c73' or '#a6dbff' -- NvimDarkBlue / NvimLightBlue
local gray = light and '#666666' or '#999999'
local dull_blue = light and '#56709a' or '#7f98bb'
local visual = light and '#add6ff' or '#264f78'     -- stronger blue for selections

local groups = {
  Keyword = { fg = gray },
  Comment = { fg = gray },
  Number = { fg = blue },
  Float = { fg = blue },
  Visual = { bg = visual, ctermbg = light and 153 or 24 },
  ['@tag.delimiter'] = { fg = fg }, -- JSX/HTML < > </ />: plain text color, not the stock teal
  ['@lsp.typemod.variable.local'] = { underline = true }, -- function-scoped variables (see init.lua for the tsc workaround)

  -- Color source for todo-comments' `info` keywords (NOTE, PERF, TEST); see init.lua
  BlankTodoInfo = { fg = dull_blue },
}

for name, def in pairs(groups) do
  vim.api.nvim_set_hl(0, name, def)
end
