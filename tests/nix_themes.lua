vim.opt.runtimepath:prepend(vim.fn.getcwd())
local themes = require("theme_tools")
local colors = require("theme_tools.colors")
local install_root = vim.fn.tempname()

themes.setup({
  persist = false,
  install = { root = install_root },
  default = "theme-tools-gruvbox-dark",
  icons = { default = "ascii" },
})
assert(vim.g.colors_name == "theme-tools-gruvbox-dark")
assert(not package.loaded["theme_tools.gruvbox_dark.palette"], "unused palette must stay lazy")
local discovered = {}
for _, theme in ipairs(themes.list()) do
  discovered[theme.name] = theme
end

local variants = {
  { name = "theme-tools-latte", background = "light", bg = "#eff1f5", fg = "#4c4f69", blue = "#1e66f5" },
  { name = "theme-tools-gruvbox-dark", background = "dark", bg = "#282828", fg = "#ebdbb2", blue = "#83a598" },
}
local function rgb(hex)
  return tonumber(hex:sub(2), 16)
end
local viewer = require("theme_tools.preview").new()
for _, variant in ipairs(variants) do
  local theme = assert(discovered[variant.name], variant.name)
  assert(theme.background == variant.background)
  local original = colors.snapshot()
  local frame, failure
  theme.transparent = true
  viewer:show(theme, function(result, err)
    frame, failure = result, err
  end)
  assert(
    vim.wait(5000, function()
      return frame ~= nil or failure ~= nil
    end),
    "preview worker did not respond"
  )
  assert(not failure, failure)
  assert(frame.background == variant.background and frame.transparent and frame.canvas == rgb(variant.bg))
  assert(vim.deep_equal(original, colors.snapshot()), "preview changed the editor")

  vim.cmd.ThemeTools(variant.name)
  assert(themes.current() == variant.name and vim.o.background == variant.background)
  local palette = themes.palette()
  assert(not palette.transparent and palette.ui.bg == variant.bg and palette.ui.fg == variant.fg)
  assert(palette.palette.blue == variant.blue and vim.g.terminal_color_4 == variant.blue)
  assert(require("lualine.themes." .. variant.name).normal.a.bg == variant.blue)
  local selected = vim.api.nvim_get_hl(0, { name = "PmenuSel" })
  assert(selected.bg and selected.bold and not selected.fg)

  themes.register(theme)
  assert(themes.set(variant.name))
  palette = themes.palette()
  assert(palette.transparent and palette.ui.bg == "NONE" and palette.palette.bg == variant.bg)
  vim.cmd.colorscheme(variant.name)
  assert(themes.palette().ui.bg == variant.bg)
end
viewer:close()
assert(not package.loaded.catppuccin and not package.loaded.dracula)
assert(vim.fn.isdirectory(install_root) == 0, "bundled themes installed a provider")
print("Gruvbox Dark and Latte: offline discovery, switching, preview, transparency and lualine passed")
