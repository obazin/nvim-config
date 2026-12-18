T.plugin 'dashboard-nvim'
local root = vim.fn.getcwd()
local directory = vim.fn.tempname()
vim.fn.mkdir(directory .. '/project', 'p')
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
for _, argument in ipairs { 'project', directory .. '/project' } do
  -- Recent files in the workspace: the dashboard lists them.
  local recent = launch({ argument }, nil, { directory .. '/project/recent.txt' })
  T.eq(directory .. '/project', recent.cwd)
  T.eq('dashboard', recent.ft)
  T.eq(vim.NIL, recent.yazi)
  -- No recent file in the workspace (missing or outside it): yazi opens.
  local fresh = launch({ argument }, nil, { directory .. '/elsewhere.txt', directory .. '/project/deleted.txt' })
  T.eq(directory .. '/project', fresh.cwd)
  T.eq(directory .. '/project/', fresh.yazi)
  assert(fresh.ft ~= 'dashboard')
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
