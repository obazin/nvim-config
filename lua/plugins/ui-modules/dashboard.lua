return {
  'nvimdev/dashboard-nvim',
  -- event = 'VimEnter',
  -- lazy = false,
  priority = 1001,
  dependencies = { { 'nvim-tree/nvim-web-devicons' } },
  config = function()
    -- If nvim was opened with a directory arg, we're already in a project
    local opened_in_dir = false
    if vim.fn.argc() == 1 then
      local arg = vim.fn.argv(0)
      if vim.fn.isdirectory(arg) == 1 then
        opened_in_dir = true
      end
    end

    -- In a workspace, list only its own recent files, leaving out nested git
    -- repositories. The startup choice between dashboard and yazi uses the
    -- same list (see autocommands.lua).
    if opened_in_dir then
      require('dashboard.utils').get_mru_list = function()
        return require('custom.recent-files').in_directory(vim.fn.getcwd())
      end
    end

    require('dashboard').setup {
      theme = 'hyper',
      hide = { statusline = not vim.g.neovide },
      packages = { enable = false },
      config = {
        week_header = {
          enable = false,
        },
        shortcut = {
          {
            desc = '󰊳 Update',
            group = '@property',
            action = 'Lazy update',
            key = 'u',
          },
          {
            icon = ' ',
            icon_hl = '@variable',
            desc = 'Find File',
            group = 'Label',
            action = 'Telescope find_files',
            key = 'f',
          },
          {
            desc = ' Grep',
            group = 'DiagnosticHint',
            action = 'Telescope live_grep',
            key = 'g',
          },
        },
        mru = {
          enable = true,
          limit = 12,
          icon = ' ',
          label = opened_in_dir and 'Recent Files in Workspace' or 'Recent Files',
          cwd_only = opened_in_dir,
        },
        project = {
          enable = not opened_in_dir,
          limit = 9,
          icon = ' ',
          label = ' Projects ',
          action = 'Telescope find_files cwd=',
        },
      },
    }
  end,
}
