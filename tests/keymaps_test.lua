vim.g.mapleader = ' '
for _, name in ipairs { 'mini.nvim', 'nvim-treesitter-textobjects', 'telescope.nvim', 'plenary.nvim' } do
  T.plugin(name)
end
package.loaded['nvim-treesitter'] = { install = function() end }
local function verify()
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

-- Loops and scopes leave Neovim's location-list and spelling keys alone.
T.eq(':lnext', vim.fn.maparg(']l', 'n', false, true).desc)
T.eq(':llast', vim.fn.maparg(']L', 'n', false, true).desc)
T.eq('', vim.fn.maparg(']s', 'n'))
for keys, description in pairs {
  [']o'] = 'Next loop start',
  ['[o'] = 'Prev loop start',
  [']O'] = 'Next loop end',
  ['[O'] = 'Prev loop end',
  [']x'] = 'Next scope',
  ['[x'] = 'Prev scope',
} do
  for _, mode in ipairs { 'n', 'x', 'o' } do
    T.eq(description, vim.fn.maparg(keys, mode, false, true).desc)
  end
end

-- ]c and [c move between changes in diff mode and between classes elsewhere.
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
for keys, method in pairs { [']c'] = 'goto_next_start', ['[c'] = 'goto_previous_start' } do
  local class_motion = vim.fn.maparg(keys, 'n', false, true)
  T.eq(1, class_motion.expr)
  assert(class_motion.callback():find(method .. "('@class.outer', 'textobjects')", 1, true))
end
