return function(c, light)
  local function mode(accent, foreground)
    return {
      a = { bg = accent, fg = foreground or c.base, gui = "bold" },
      b = { bg = c.surface0, fg = c.text },
    }
  end

  local bright_foreground = light and "#1e1e2e" or c.base
  local normal = mode(c.blue)
  normal.c = { bg = c.mantle, fg = c.text }
  return {
    normal = normal,
    insert = mode(c.green, bright_foreground),
    terminal = mode(c.green, bright_foreground),
    command = mode(c.peach, bright_foreground),
    visual = mode(c.mauve),
    replace = mode(c.red),
    inactive = {
      a = { bg = c.mantle, fg = c.subtext0 },
      b = { bg = c.mantle, fg = c.subtext0 },
      c = { bg = c.mantle, fg = c.subtext0 },
    },
  }
end
