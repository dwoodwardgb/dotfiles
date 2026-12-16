-- Name:        blank
-- Description: Neovim's stock default theme, with a handful of changes:
--                white (light) / black (dark) background for the editor and
--                floating windows, instead of the default's grays
--                light blue  current row, visual selection
--                gray        keywords, comments
--                blue        numbers
--                plain       JSX/HTML tag delimiters
--                underlined  function-scoped variables
--                dull blue   todo-comments `info` keywords (NOTE, PERF, TEST)
--              Everything else (chrome, diffs, search, strings, functions,
--              fields, ...) is inherited from the default theme. In light mode
--              the chrome grays (cursorline, tabs, statusline, popup menu,
--              visual) are lightened, since the stock ones are too dark.

-- `highlight clear` resets every group to the built-in defaults, which are the
-- stock default theme's colors.
vim.cmd.highlight 'clear'
vim.g.colors_name = 'blank'

local light = vim.o.background == 'light'

-- One background color for the editor and floating windows, instead of the
-- default's grays. Any group painted with either stock gray (Normal's or
-- NormalFloat's) is switched to it; groups that only inherit pick it up.
local bg = light and 0xffffff or 0x000000
local fg = vim.api.nvim_get_hl(0, { name = 'Normal' }).fg
local remap = {
  [vim.api.nvim_get_hl(0, { name = 'Normal' }).bg] = bg,
  [vim.api.nvim_get_hl(0, { name = 'NormalFloat' }).bg] = bg,
}
-- Light mode only: the default's chrome grays (cursorline, tabline, statusline,
-- popup menu, visual selection) are too dark against white, so lighten them.
local chrome_light, chrome_mid = 0xe6e6e6, 0xc8c8c8
if light then
  remap[vim.api.nvim_get_color_by_name 'NvimLightGrey3'] = chrome_light -- was #c4c6cd
  remap[vim.api.nvim_get_color_by_name 'NvimLightGrey4'] = chrome_mid -- was #9b9ea4
end
-- Nearest 256-color equivalents, for terminals running without termguicolors.
-- The stock chrome relies on `cterm = { reverse }`, which paints black blocks
-- there, so drop it from the groups we lighten and give them a real ctermbg.
local cterm_for = { [chrome_light] = 254, [chrome_mid] = 251 }
for name, def in pairs(vim.api.nvim_get_hl(0, {})) do
  if not def.link and remap[def.bg] then
    def.bg = remap[def.bg]
    if cterm_for[def.bg] then
      def.cterm, def.ctermfg, def.ctermbg = nil, nil, cterm_for[def.bg]
    end
    vim.api.nvim_set_hl(0, name, def)
  end
end

-- Stock Neovim blue (dark variant on light, light variant on dark).
local blue = light and '#004c73' or '#a6dbff' -- NvimDarkBlue / NvimLightBlue
local gray = light and '#666666' or '#999999'
local dull_blue = light and '#56709a' or '#7f98bb'
local cursorline = light and '#eaf2fc' or '#1a2230' -- faint blue wash for the current row
local visual = light and '#add6ff' or '#264f78'     -- stronger blue for selections

local groups = {
  Keyword = { fg = gray },
  Comment = { fg = gray },
  Number = { fg = blue },
  Float = { fg = blue },
  CursorLine = { bg = cursorline, ctermbg = light and 255 or 235 },
  Visual = { bg = visual, ctermbg = light and 153 or 24 },
  ['@tag.delimiter'] = { fg = fg }, -- JSX/HTML < > </ />: plain text color, not the stock teal
  ['@lsp.typemod.variable.local'] = { underline = true }, -- function-scoped variables (see init.lua for the tsc workaround)

  -- Color source for todo-comments' `info` keywords (NOTE, PERF, TEST); see init.lua
  BlankTodoInfo = { fg = dull_blue },
}

if light then
  -- The stock selected-entry / active-tab styles rely on `reverse` / bold alone,
  -- which turns black (menu) or is invisible (tab) against the lightened grays.
  groups.PmenuSel = { bg = chrome_mid, ctermbg = cterm_for[chrome_mid] }
  groups.TabLineSel = { bg = chrome_mid, ctermbg = cterm_for[chrome_mid], bold = true }
  -- render-markdown paints code blocks (and so LSP hover / signature popups, which
  -- are markdown) with ColorColumn, whose stock gray is far too heavy on white.
  groups.RenderMarkdownCode = { bg = 0xf0f0f0, ctermbg = 255 }
  groups.FloatBorder = { fg = 0x9b9ea4, bg = bg } -- visible border on the white float background
end

for name, def in pairs(groups) do
  vim.api.nvim_set_hl(0, name, def)
end
