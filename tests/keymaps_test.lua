vim.g.mapleader = ' '
for _, name in ipairs { 'mini.nvim', 'nvim-treesitter-textobjects', 'telescope.nvim', 'plenary.nvim' } do
  T.plugin(name)
end
package.loaded['nvim-treesitter'] = { install = function() end }
-- Neovim's default bracket mappings (]l, ]q, ]d, ...), before any setup.
local function bracket_mappings()
  local mappings = {}
  for _, mode in ipairs { 'n', 'x', 'o' } do
    for _, mapping in ipairs(vim.api.nvim_get_keymap(mode)) do
      if mapping.lhs:match '^[%[%]]' then
        mappings[mode .. ' ' .. mapping.lhs] = mapping.desc or mapping.rhs or ''
      end
    end
  end
  return mappings
end
local defaults = bracket_mappings()
assert(defaults['n ]l'], "Neovim's default ]l is missing")
-- Built-in bracket commands (not mappings) that must stay unmapped.
local builtins = { 'f', 'm', 'M', 'c', 'C', 'i', 'I', 'z', 's', 'S' }
local function verify()
  local current = bracket_mappings()
  for key, description in pairs(defaults) do
    T.eq(description, current[key])
  end
  for _, mode in ipairs { 'n', 'x', 'o' } do
    for _, letter in ipairs(builtins) do
      for _, bracket in ipairs { ']', '[' } do
        T.eq('', vim.fn.maparg(bracket .. letter, mode))
      end
    end
  end
  for _, mode in ipairs { 'o', 'x' } do
    T.eq('Select outer part of a loop', vim.fn.maparg('al', mode, false, true).desc)
    T.eq('Select inner part of a loop', vim.fn.maparg('il', mode, false, true).desc)
  end
  for _, mode in ipairs { 'o', 'x' } do
    -- l and r are motions and commands: a longer mapping would make them wait.
    for _, mapping in ipairs(vim.api.nvim_get_keymap(mode)) do
      assert(not mapping.lhs:match '^[lr].', 'Mapping delays ' .. mapping.lhs:sub(1, 1) .. ': ' .. mapping.lhs)
    end
    T.eq('Select the name or key side of an assignment', vim.fn.maparg('ik', mode, false, true).desc)
    T.eq('Select the value side of an assignment', vim.fn.maparg('iv', mode, false, true).desc)
  end
  T.eq('Swap next function', vim.fn.maparg(' sxm', 'n', false, true).desc)
  T.eq('', vim.fn.maparg(' sx:', 'n'))
  T.eq('[S]earch files by [M]odified date', vim.fn.maparg(' sm', 'n', false, true).desc)
  T.eq('', vim.fn.maparg('sa', 'n'))
  assert(vim.fn.maparg('gsa', 'n') ~= '')
end
require('plugins.lang.treesitter').config()
require('plugins.ui-modules.mini').config()
require('plugins.ui-modules.telescope').config()
verify()
-- Reversing setup order must not change ownership of the loop mappings.
require('plugins.ui-modules.mini').config()
require('plugins.lang.treesitter').config()
verify()

local executable, notify = vim.fn.executable, vim.notify
local warnings = {}
vim.fn.executable = function(name)
  return name == 'tree-sitter' and 0 or executable(name)
end
vim.notify = function(message, level)
  table.insert(warnings, { message, level })
end
require('plugins.lang.treesitter').config()
T.eq(1, #warnings)
T.eq(vim.log.levels.WARN, warnings[1][2])
vim.fn.executable, vim.notify = executable, notify

-- ik and iv select the two sides of an assignment from anywhere in it.
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'local name = compute(value)' })
vim.bo.filetype = 'lua'
vim.treesitter.start(0, 'lua')
for _, case in ipairs {
  { column = 20, keys = 'yik', expected = 'name' },
  { column = 7, keys = 'yiv', expected = 'compute(value)' },
} do
  vim.api.nvim_win_set_cursor(0, { 1, case.column })
  vim.fn.setreg('"', '')
  vim.api.nvim_feedkeys(case.keys, 'xt', false)
  T.eq(case.expected, vim.fn.getreg '"')
end

-- Tree-sitter motions: ]g / [g, then the selection's letter; uppercase for the end.
for letter, name in pairs {
  f = 'function call',
  m = 'function definition',
  c = 'class',
  i = 'conditional',
  l = 'loop',
} do
  for _, mode in ipairs { 'n', 'x', 'o' } do
    T.eq('Next ' .. name .. ' start', vim.fn.maparg(']g' .. letter, mode, false, true).desc)
    T.eq('Previous ' .. name .. ' start', vim.fn.maparg('[g' .. letter, mode, false, true).desc)
    T.eq('Next ' .. name .. ' end', vim.fn.maparg(']g' .. letter:upper(), mode, false, true).desc)
    T.eq('Previous ' .. name .. ' end', vim.fn.maparg('[g' .. letter:upper(), mode, false, true).desc)
  end
end
for _, mode in ipairs { 'n', 'x', 'o' } do
  T.eq('Next scope', vim.fn.maparg(']gs', mode, false, true).desc)
  T.eq('Previous scope', vim.fn.maparg('[gs', mode, false, true).desc)
  -- The temporary keys from before the remap are gone.
  for _, keys in ipairs { ']o', '[o', ']O', '[O', ']F', '[F', ']x', '[x', ']z' } do
    T.eq('', vim.fn.maparg(keys, mode))
  end
end
vim.api.nvim_buf_set_lines(0, 0, -1, false, {
  '-- header',
  'local function first()',
  '  if ready then',
  '    call(value)',
  '  end',
  'end',
  'for index = 1, 3 do',
  '  print(index)',
  'end',
})
vim.treesitter.start(0, 'lua')
for _, case in ipairs {
  { from = 1, keys = ']gm', line = 2 },
  { from = 1, keys = ']gi', line = 3 },
  { from = 1, keys = ']gf', line = 4 },
  { from = 1, keys = ']gl', line = 7 },
  { from = 1, keys = ']gM', line = 6 },
  { from = 9, keys = '[gm', line = 2 },
  { from = 9, keys = '[gI', line = 5 },
} do
  vim.api.nvim_win_set_cursor(0, { case.from, 0 })
  vim.api.nvim_feedkeys(case.keys, 'xt', false)
  T.eq(case.line, vim.api.nvim_win_get_cursor(0)[1])
end
-- With an operator and in Visual mode, the motion reaches the next loop.
vim.api.nvim_win_set_cursor(0, { 6, 0 })
vim.fn.setreg('"', '')
vim.api.nvim_feedkeys('y]gl', 'xt', false)
T.eq('end\n', vim.fn.getreg('"'):sub(1, 4))
vim.api.nvim_feedkeys('v]gl', 'xt', false)
T.eq(7, vim.fn.line '.')
vim.api.nvim_feedkeys(vim.keycode '<Esc>', 'xt', false)

-- Built-in ]c and [c move between diff changes.
vim.cmd.tabnew()
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'two', 'three', 'four', 'five', 'six', 'seven' })
vim.cmd.diffthis()
vim.cmd.vnew()
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'one', 'TWO', 'three', 'four', 'five', 'SIX', 'seven' })
vim.cmd.diffthis()
vim.api.nvim_win_set_cursor(0, { 1, 0 })
vim.api.nvim_feedkeys(']c', 'xt', false)
T.eq(2, vim.api.nvim_win_get_cursor(0)[1])
vim.api.nvim_feedkeys(']c', 'xt', false)
T.eq(6, vim.api.nvim_win_get_cursor(0)[1])
vim.api.nvim_feedkeys('[c', 'xt', false)
T.eq(2, vim.api.nvim_win_get_cursor(0)[1])
vim.cmd 'diffoff!'
