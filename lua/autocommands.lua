--  See `:help lua-guide-autocommands`

-- Highlight when yanking (copying) text
--  Try it with `yap` in normal mode
--  See `:help vim.highlight.on_yank()`
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.highlight.on_yank()
  end,
})

-- Dashboard already handles an empty startup and excludes stdin. Extend it
-- only for a single directory argument; resolve relative paths before chdir.
-- Show the dashboard when the workspace has recent files to offer, otherwise
-- open yazi on it. Neovim's builtin directory browser is disabled in yazi.lua.
if vim.fn.argc() == 1 and vim.fn.isdirectory(vim.fn.argv(0)) == 1 then
  local directory = vim.fn.fnamemodify(vim.fn.argv(0), ':p')

  vim.api.nvim_create_autocmd('VimEnter', {
    group = vim.api.nvim_create_augroup('startup-directory', { clear = true }),
    once = true,
    callback = function()
      vim.schedule(function()
        local directory_buffer = vim.api.nvim_get_current_buf()
        if vim.fn.isdirectory(vim.api.nvim_buf_get_name(directory_buffer)) ~= 1 or vim.bo.modified then
          return
        end
        vim.api.nvim_set_current_dir(directory)
        -- Swap the directory buffer for an empty one first: yazi.nvim loads on
        -- VeryLazy and replaces any buffer still named after a directory with
        -- yazi, which would hide the dashboard. It also leaves yazi a normal
        -- buffer to return to.
        vim.api.nvim_win_set_buf(0, vim.api.nvim_create_buf(true, false))
        pcall(vim.api.nvim_buf_delete, directory_buffer, { force = true })
        -- Same list the dashboard shows (see plugins/ui-modules/dashboard.lua).
        if #require('custom.recent-files').in_directory(directory) > 0 then
          vim.cmd 'Dashboard'
        else
          require('yazi').yazi(nil, directory)
        end
      end)
    end,
  })
end
