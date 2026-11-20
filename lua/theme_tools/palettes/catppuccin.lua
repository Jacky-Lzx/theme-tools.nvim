return function()
  -- Never initialize another provider just to read its palette.
  if not package.loaded.catppuccin then
    return
  end
  local c = require("catppuccin.palettes").get_palette()
  return require("theme_tools.palettes.mocha")(c)
end
