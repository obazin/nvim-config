local root = assert(vim.env.AUDIT_CONFIG_ROOT)
vim.opt.rtp:prepend(root)
vim.opt.rtp:prepend(vim.fn.stdpath 'data' .. '/lazy/lazy.nvim')
if vim.env.AUDIT_NEOVIDE == '1' then
  vim.g.neovide = true
end
local errors = {}
local notify = vim.notify
vim.notify = function(message, level, opts)
  if level == vim.log.levels.ERROR then
    table.insert(errors, message)
  end
  return notify(message, level, opts)
end
local setup = require('lazy').setup
require('lazy').setup = function(spec)
  return setup(spec, {
    install = { missing = false },
    checker = { enabled = false },
    change_detection = { enabled = false },
    lockfile = vim.env.AUDIT_LOCKFILE,
    performance = { rtp = { paths = { root } } },
  })
end
local treesitter = require 'plugins.lang.treesitter'
local configure = treesitter.config
treesitter.config = function()
  require('nvim-treesitter').install = function() end -- No downloads in tests.
  configure()
end
require('plugins.ai.claudecode').opts.auto_start = false -- No listening service in tests.
dofile(root .. '/init.lua')
vim.api.nvim_create_autocmd('VimEnter', {
  callback = function()
    vim.defer_fn(function()
      local ok, err = xpcall(function()
        local plugins = {}
        for name, plugin in pairs(require('lazy.core.config').plugins) do
          plugins[name] = not not plugin._.loaded
        end
        local debug_keys = {}
        for _, keys in ipairs { ' db', ' dc', ' du' } do
          debug_keys[#debug_keys + 1] = vim.fn.maparg(keys, 'n', false, true).desc or ''
        end
        -- Requiring dap, as rustaceanvim does, loads it with the UI listeners.
        require 'dap'
        local debug_ui = require('dap').listeners.before.launch.dapui_config ~= nil
        require('lazy.manage.lock').update()
        io.stdout:write(vim.json.encode {
          plugins = plugins,
          errors = errors,
          errmsg = vim.v.errmsg,
          messages = vim.api.nvim_exec2('messages', { output = true }).output,
          timeoutlen = vim.o.timeoutlen,
          lazydev = vim.fn.exists ':LazyDev',
          loop = vim.fn.maparg('il', 'o', false, true).desc,
          swap = vim.fn.maparg(' sxm', 'n', false, true).desc,
          search = vim.fn.maparg(' sm', 'n', false, true).desc,
          snippets = require('blink.cmp.config').snippets.preset,
          -- Built-in keys plugins must leave alone, in the opened file buffer.
          builtin_keys = vim.tbl_map(function(key)
            local mapping = vim.fn.maparg(key[2], key[1], false, true)
            return mapping.desc or mapping.rhs or (mapping.callback and 'callback') or ''
          end, {
            { 'n', '{' },
            { 'n', '}' },
            { 'x', '{' },
            { 'o', '}' },
            { 'n', 'S' },
            { 'x', 'S' },
            { 'o', 'S' },
            { 'x', 'R' },
            { 'o', 'R' },
          }),
          aerial = package.loaded.aerial ~= nil,
          flash = vim.tbl_map(function(key)
            return vim.fn.maparg(key[2], key[1], false, true).desc or ''
          end, { { 'n', 'gS' }, { 'x', 'gS' }, { 'o', 'gS' }, { 'x', 'gR' }, { 'o', 'gR' }, { 'n', 'gR' } }),
          window_navigation = vim.tbl_map(function(key)
            local mapping = vim.fn.maparg(key, 'n', false, true)
            return mapping.desc or mapping.rhs or ''
          end, { '<C-h>', '<C-j>', '<C-k>', '<C-l>' }),
          debug_keys = debug_keys,
          debug_ui = debug_ui,
          dap_command = vim.fn.exists ':DapContinue',
          symbols = { vim.fn.maparg(']y', 'n', false, true).desc, vim.fn.maparg('[y', 'n', false, true).desc },
        })
      end, debug.traceback)
      if not ok then
        io.stderr:write(err)
        vim.cmd 'cquit 1'
      end
      vim.cmd 'qa!'
    end, 300)
  end,
})
