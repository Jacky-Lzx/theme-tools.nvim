local M = {}

local local_palettes = {
  ["theme-tools-mocha"] = "theme_tools.mocha.palette",
  ["theme-tools-gruvbox-dark"] = "theme_tools.gruvbox_dark.palette",
  ["theme-tools-latte"] = "theme_tools.latte.palette",
}

function M.base()
  local name = vim.g.colors_name or "default"
  local path = local_palettes[name]
  if path then
    return require("theme_tools.palettes.mocha")(require(path))
  end
  local adapter = name:match("^catppuccin") and "catppuccin"
    or (name == "theme-tools-dracula" or name:match("^dracula")) and "dracula"
  if adapter then
    return require("theme_tools.palettes." .. adapter)()
  end
end

function M.resolve()
  return require("theme_tools.palettes.fallback").resolve(M.base())
end

return M
