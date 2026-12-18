return {
  'mikavilpas/yazi.nvim',
  event = 'VeryLazy',
  -- The `yazi-plugin/yazi-plugins` submodule is only used for the plugin's own
  -- tests; skipping it avoids "could not reset submodule index" on update.
  submodules = false,
  dependencies = {
    -- check the installation instructions at
    -- https://github.com/folke/snacks.nvim
    'folke/snacks.nvim',
  },
  keys = {
    -- 👇 in this section, choose your own keymappings!
    {
      '<leader>-',
      mode = { 'n', 'v' },
      '<cmd>Yazi<cr>',
      desc = 'Open yazi at the current file',
    },
    {
      -- Open in the current working directory
      '<leader>f',
      '<cmd>Yazi cwd<cr>',
      desc = "Open the file manager in nvim's working directory",
    },
    {
      '<c-up>',
      '<cmd>Yazi toggle<cr>',
      desc = 'Resume the last yazi session',
    },
  },
  ---@type YaziConfig | {}
  opts = {
    -- Open yazi instead of a directory listing for `:edit <directory>`. Startup
    -- with a directory argument is handled in autocommands.lua.
    open_for_directories = true,
    keymaps = {
      show_help = '<f1>',
    },
  },
  -- 👇 if you use `open_for_directories=true`, this is recommended
  init = function()
    -- More details: https://github.com/mikavilpas/yazi.nvim/issues/802
    -- vim.g.loaded_netrw = 1
    vim.g.loaded_netrwPlugin = 1
    -- Neovim 0.13+ ships its own directory browser (`:h dir`); disable it too.
    vim.g.loaded_nvim_dir_plugin = 1
  end,
}
