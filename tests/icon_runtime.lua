vim.opt.runtimepath:prepend(vim.fn.getcwd())
local providers = require("theme_tools.icons.providers")
local original, loaded = vim.o.runtimepath, package.loaded["nvim-web-devicons"]
local setups = 0
local provider = {
  setup = function(opts)
    setups = setups + 1
    assert(opts.test)
  end,
  get_icon = function()
    return "icon", "Normal"
  end,
  refresh = function() end,
}
package.loaded["nvim-web-devicons"] = provider
local function encode(path)
  return vim.fn.escape(path, ",\\")
end
for _, case in ipairs({
  { provider = "/fixture/provider", other = "/fixture/other", tail = "/fixture/tail" },
  { provider = "/fixture/provider,中文", other = "/fixture/space here,comma", tail = [[/fixture/back\slash]] },
}) do
  local source = encode(case.other)
    .. ","
    .. encode(case.provider)
    .. ","
    .. encode(case.tail)
    .. ","
    .. encode(case.provider)
  vim.o.runtimepath = source
  local set, writes = vim.api.nvim_set_option_value, 0
  vim.api.nvim_set_option_value = function(name, ...)
    if name == "runtimepath" then
      writes = writes + 1
    end
    return set(name, ...)
  end
  local icon = providers.load("devicons", case.provider, { test = true })
  assert(writes == 1, "Reordering must update runtimepath once")
  assert(vim.o.runtimepath == encode(case.provider) .. "," .. encode(case.other) .. "," .. encode(case.tail))
  assert(icon.get("file", "source.lua") == "icon")
  assert(package.loaded["nvim-web-devicons"] == provider)
  providers.load("devicons", case.provider, { test = true })
  assert(writes == 1, "Already preferred providers must not invalidate runtimepath")
  vim.api.nvim_set_option_value = set
end
assert(setups == 4, "Provider setup contract changed")
vim.o.runtimepath = original
package.loaded["nvim-web-devicons"] = loaded
print(
  "Icon runtime: one write, no-op reuse, duplicate removal, comma/Unicode/backslash paths and module identity passed"
)
