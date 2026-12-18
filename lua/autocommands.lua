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

  -- Same filter as the dashboard's `mru.cwd_only` list: readable files below
  -- the workspace directory.
  local function has_recent_files()
    for _, recent_file in ipairs(vim.v.oldfiles or {}) do
      local path = vim.fn.fnamemodify(recent_file, ':p')
      if vim.fn.filereadable(path) == 1 and path:sub(1, #directory) == directory then
        return true
      end
    end
    return false
  end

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
        if has_recent_files() then
          vim.cmd 'Dashboard'
          return
        end
        -- Swap the directory buffer for an empty one first, so loading yazi
        -- does not also hijack it and yazi has a normal buffer to return to.
        vim.api.nvim_win_set_buf(0, vim.api.nvim_create_buf(true, false))
        pcall(vim.api.nvim_buf_delete, directory_buffer, { force = true })
        require('yazi').yazi(nil, directory)
      end)
    end,
  })
end
