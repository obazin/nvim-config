vim.g.mapleader = ' '
require 'keymaps'
local path = vim.fn.tempname()
vim.fn.writefile({ 'original' }, path)
vim.cmd.edit(path)
for _, escape in ipairs { 'jj', 'jk' } do
  vim.api.nvim_feedkeys('A changed' .. escape, 'xt', false)
  T.eq({ 'original' }, vim.fn.readfile(path))
  T.eq(true, vim.bo.modified)
end
vim.api.nvim_feedkeys(' ww', 'xt', false)
T.eq(false, vim.bo.modified)
T.eq(vim.api.nvim_buf_get_lines(0, 0, -1, false), vim.fn.readfile(path))
vim.fn.delete(path)

-- Native commenting covers the configured line/selection workflow.
vim.bo.commentstring = '-- %s'
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'local value = 1', 'return value' })
vim.api.nvim_win_set_cursor(0, { 1, 0 })
vim.api.nvim_feedkeys('gcc', 'xt', false)
T.eq('-- local value = 1', vim.api.nvim_buf_get_lines(0, 0, 1, false)[1])
vim.api.nvim_feedkeys('gcc', 'xt', false)
T.eq('local value = 1', vim.api.nvim_buf_get_lines(0, 0, 1, false)[1])
vim.api.nvim_feedkeys('Vjgc', 'xt', false)
T.eq({ '-- local value = 1', '-- return value' }, vim.api.nvim_buf_get_lines(0, 0, -1, false))

-- Enter changes the word under the cursor in a file buffer...
local enter = vim.keycode '<CR>'
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'alpha beta', 'gamma beta' })
vim.api.nvim_win_set_cursor(0, { 1, 6 })
vim.api.nvim_feedkeys(enter .. 'delta' .. vim.keycode '<Esc>', 'xt', false)
T.eq('alpha delta', vim.api.nvim_buf_get_lines(0, 0, 1, false)[1])
-- ...but jumps to the selected entry in quickfix and location lists.
local file_buffer = vim.api.nvim_get_current_buf()
local entries = { { bufnr = file_buffer, lnum = 2, col = 7, text = 'beta' } }
local lists = {
  copen = function()
    vim.fn.setqflist(entries)
  end,
  lopen = function()
    vim.fn.setloclist(0, entries)
  end,
}
for open, fill in pairs(lists) do
  vim.api.nvim_set_current_buf(file_buffer)
  fill()
  vim.cmd(open)
  T.eq('qf', vim.bo.filetype)
  vim.v.errmsg = ''
  vim.api.nvim_feedkeys(enter, 'xt', false)
  T.eq('', vim.v.errmsg)
  T.eq(file_buffer, vim.api.nvim_get_current_buf())
  T.eq({ 2, 6 }, vim.api.nvim_win_get_cursor(0))
  vim.cmd 'cclose | lclose'
end

-- Pasting over a selection replaces it in place and keeps the register.
local function paste(lines, cursor, keys)
  vim.api.nvim_buf_set_lines(0, 0, -1, false, lines)
  vim.api.nvim_win_set_cursor(0, cursor)
  vim.fn.setreg('"', 'BAZ', 'v')
  vim.api.nvim_feedkeys(keys, 'xt', false)
  T.eq('BAZ', vim.fn.getreg '"')
  return vim.api.nvim_buf_get_lines(0, 0, -1, false)
end
T.eq({ 'foo BAZ' }, paste({ 'foo bar' }, { 1, 4 }, 'viwp'))
T.eq({ 'BAZ bar' }, paste({ 'foo bar' }, { 1, 0 }, 'viwp'))
T.eq({ 'foo BAZ', 'next BAZ' }, paste({ 'foo bar', 'next word' }, { 1, 4 }, 'viwpjwviwp'))
vim.fn.setreg('"', 'BAZ', 'V')
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'first', 'last' })
vim.api.nvim_win_set_cursor(0, { 2, 0 })
vim.api.nvim_feedkeys('Vp', 'xt', false)
T.eq({ 'first', 'BAZ' }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
-- Select mode types over the selection instead of pasting.
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'foo bar' })
vim.api.nvim_win_set_cursor(0, { 1, 4 })
vim.api.nvim_feedkeys('viw' .. vim.keycode '<C-g>' .. 'pop' .. vim.keycode '<Esc>', 'xt', false)
T.eq({ 'foo pop' }, vim.api.nvim_buf_get_lines(0, 0, -1, false))

-- Yanked and put text is briefly highlighted, including a paste over a selection.
require 'autocommands'
local highlight = vim.api.nvim_create_namespace 'nvim.hl.events'
local function highlighted_lines()
  local lines = {}
  for _, mark in ipairs(vim.api.nvim_buf_get_extmarks(0, highlight, 0, -1, {})) do
    table.insert(lines, mark[2] + 1)
  end
  return lines
end
local function cleared()
  return vim.wait(1000, function()
    return #highlighted_lines() == 0
  end)
end
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'first', 'second', 'third' })
vim.api.nvim_win_set_cursor(0, { 1, 0 })
vim.api.nvim_feedkeys('yy', 'xt', false)
T.eq({ 1 }, highlighted_lines())
assert(cleared(), 'The yank highlight did not clear')
vim.api.nvim_win_set_cursor(0, { 3, 0 })
vim.api.nvim_feedkeys('p', 'xt', false)
T.eq({ 'first', 'second', 'third', 'first' }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
T.eq({ 4 }, highlighted_lines())
assert(cleared(), 'The put highlight did not clear')
vim.fn.setreg('"', 'NEW', 'v')
vim.api.nvim_win_set_cursor(0, { 2, 0 })
vim.api.nvim_feedkeys('viwp', 'xt', false)
T.eq('NEW', vim.api.nvim_buf_get_lines(0, 1, 2, false)[1])
T.eq({ 2 }, highlighted_lines())

-- <C-p> puts on a new line without opening the command line.
local command_lines = 0
vim.api.nvim_create_autocmd('CmdlineEnter', {
  callback = function()
    command_lines = command_lines + 1
  end,
})
vim.api.nvim_buf_set_lines(0, 0, -1, false, { 'first', 'second' })
vim.fn.setreg('"', 'pasted', 'v')
vim.api.nvim_win_set_cursor(0, { 1, 0 })
vim.api.nvim_feedkeys(vim.keycode '<C-p>', 'xt', false)
T.eq({ 'first', 'pasted', 'second' }, vim.api.nvim_buf_get_lines(0, 0, -1, false))
T.eq(0, command_lines)
