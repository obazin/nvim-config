T.plugin 'dashboard-nvim'
local root = vim.fn.getcwd()
local directory = vim.fn.tempname()
vim.fn.mkdir(directory .. '/project', 'p')
-- Neovim reports resolved working directories; on macOS the temporary
-- directory lives behind a symlink (/var -> /private/var).
directory = assert(vim.uv.fs_realpath(directory))
local function launch(args, stdin, oldfiles)
  local cmd = { vim.v.progpath, '--headless', '-i', 'NONE', '-u', root .. '/tests/fixtures/dashboard_init.lua' }
  vim.list_extend(cmd, args)
  local result = vim
    .system(cmd, {
      cwd = directory,
      env = { AUDIT_CONFIG_ROOT = root, AUDIT_OLDFILES = vim.json.encode(oldfiles or {}) },
      stdin = stdin,
      text = true,
    })
    :wait(5000)
  T.eq(0, result.code)
  T.eq('', result.stderr)
  return vim.json.decode(result.stdout)
end
vim.fn.writefile({ 'recent' }, directory .. '/project/recent.txt')
vim.fn.writefile({ 'elsewhere' }, directory .. '/elsewhere.txt')
vim.fn.mkdir(directory .. '/project/nested/.git', 'p')
vim.fn.writefile({ 'nested' }, directory .. '/project/nested/inner.txt')
local function contains(lines, text)
  return table.concat(lines, '\n'):find(text, 1, true) ~= nil
end
for _, argument in ipairs { 'project', directory .. '/project' } do
  -- Recent files in the workspace: the dashboard lists them.
  local recent = launch({ argument }, nil, { directory .. '/project/recent.txt' })
  T.eq(directory .. '/project', recent.cwd)
  T.eq('dashboard', recent.ft)
  -- A buffer still named after the directory would be replaced by yazi.nvim.
  T.eq('', recent.name)
  T.eq(vim.NIL, recent.yazi)
  -- The list leaves out files of a nested git repository.
  local mixed = launch(
    { argument },
    nil,
    { directory .. '/project/nested/inner.txt', directory .. '/project/recent.txt' }
  )
  T.eq('dashboard', mixed.ft)
  assert(contains(mixed.lines, 'recent.txt'))
  assert(not contains(mixed.lines, 'inner.txt'))
  -- No recent file in the workspace (missing or outside it): yazi opens.
  local fresh = launch(
    { argument },
    nil,
    { directory .. '/elsewhere.txt', directory .. '/project/deleted.txt', directory .. '/project/nested/inner.txt' }
  )
  T.eq(directory .. '/project', fresh.cwd)
  T.eq(directory .. '/project/', fresh.yazi)
  assert(fresh.ft ~= 'dashboard')
end
-- A workspace reached through a symlink matches its recent files whichever
-- path they were opened by, and lists each file once.
assert(vim.uv.fs_symlink(directory .. '/project', directory .. '/link'))
for _, oldfiles in ipairs {
  { directory .. '/link/recent.txt' },
  { directory .. '/project/recent.txt' },
  { directory .. '/link/recent.txt', directory .. '/project/recent.txt' },
} do
  for _, argument in ipairs { 'link', directory .. '/link', 'project' } do
    local linked = launch({ argument }, nil, oldfiles)
    T.eq('dashboard', linked.ft)
    T.eq(vim.NIL, linked.yazi)
    local listed = vim.tbl_filter(function(line)
      return line:find('recent.txt', 1, true) ~= nil
    end, linked.lines)
    T.eq(1, #listed)
  end
end
local piped = launch({ '-' }, 'piped content\n')
T.eq({ 'piped content' }, piped.lines)
assert(piped.ft ~= 'dashboard')
T.eq('dashboard', launch({}).ft)
vim.fn.writefile({ 'a regular file' }, directory .. '/file.txt')
local file = launch { 'file.txt' }
T.eq({ 'a regular file' }, file.lines)
assert(file.ft ~= 'dashboard')
vim.fn.delete(directory, 'rf')
