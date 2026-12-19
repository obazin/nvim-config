local has = vim.fn.has
vim.fn.has = function(name)
  -- A 0.12 release: older than the vim.hl.hl_op(), vim.uri.from_buf() and
  -- autocommand `buf` key APIs the configuration uses.
  return name == 'nvim-0.13' and 0 or has(name)
end
local ok, err = pcall(dofile, 'init.lua')
T.eq(false, ok)
assert(err:find('requires Neovim 0.13', 1, true))
local errors = {}
for _, method in ipairs { 'info', 'ok', 'warn' } do
  vim.health[method] = function() end
end
local sections = {}
vim.health.start = function(name)
  table.insert(sections, name)
end
vim.health.error = function(message)
  table.insert(errors, message)
end
require('plugins.health').check()
T.eq(1, #errors)
assert(errors[1]:find('requires 0.13', 1, true))
vim.fn.has = has
errors = {}
require('plugins.health').check()
T.eq({}, errors)
T.eq({ 'Neovim configuration', 'Neovim configuration' }, sections)
