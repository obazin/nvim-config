T.plugin 'lazy.nvim'
T.plugin 'toggleterm.nvim'
local root = vim.fn.getcwd()
for _, gui in ipairs { '0', '1' } do
  local lockfile = vim.fn.tempname()
  vim.fn.writefile(vim.fn.readfile 'lazy-lock.json', lockfile)
  local result = vim
    .system({
      vim.v.progpath,
      '--headless',
      '-i',
      'NONE',
      '-u',
      root .. '/tests/fixtures/startup_init.lua',
      root .. '/init.lua',
    }, { text = true, env = { AUDIT_CONFIG_ROOT = root, AUDIT_NEOVIDE = gui, AUDIT_LOCKFILE = lockfile } })
    :wait(15000)
  T.eq(0, result.code)
  T.eq('', result.stderr)
  local report = vim.json.decode(result.stdout)
  T.eq({}, report.errors)
  T.eq('', report.errmsg)
  T.eq('', report.messages)
  T.eq(gui == '1' and 800 or 500, report.timeoutlen)
  T.eq(gui == '1', report.plugins['toggleterm.nvim'] == true)
  T.eq(2, report.lazydev)
  T.eq('default', report.snippets)
  T.eq('Select inner part of a loop', report.loop)
  T.eq('Swap next function', report.swap)
  T.eq('[S]earch files by [M]odified date', report.search)
  -- Paragraph motions, S (change line) and Visual R (replace lines) stay built-in.
  T.eq(true, report.aerial)
  -- The debugger waits for its first key, command or require.
  T.eq(false, report.plugins['nvim-dap'])
  T.eq(false, report.plugins['nvim-dap-ui'])
  T.eq({ 'Debug: Toggle Breakpoint', 'Debug: Continue', 'Debug: Toggle UI' }, report.debug_keys)
  T.eq(2, report.dap_command)
  T.eq(true, report.debug_ui)
  -- The tmux or herdr navigator owns CTRL+<hjkl>.
  for _, navigation in ipairs(report.window_navigation) do
    assert(navigation:find 'Navigate' or navigation:find 'TmuxNavigate', 'Unexpected window key: ' .. navigation)
  end
  -- Flash's Tree-sitter actions; Normal-mode gR stays Virtual Replace.
  local jump, search = 'Flash Treesitter', 'Treesitter Search'
  T.eq({ jump, jump, jump, search, search, '' }, report.flash)
  T.eq({ 'Next outline symbol', 'Previous outline symbol' }, report.symbols)
  T.eq({ '', '', '', '', '', '', '', '', '' }, report.builtin_keys)
  for _, removed in ipairs { 'nvim-lint', 'LuaSnip', 'Comment.nvim' } do
    T.eq(nil, report.plugins[removed])
  end
  local lock = vim.json.decode(table.concat(vim.fn.readfile(lockfile), '\n'))
  T.eq('50ea089fc548917cc3cc16b46a8211833b9e3c7c', lock['toggleterm.nvim'].commit)
  vim.fn.delete(lockfile)
end
