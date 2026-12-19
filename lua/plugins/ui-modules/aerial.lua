return {
  'stevearc/aerial.nvim',
  event = { 'BufReadPre', 'BufNewFile' },
  cmd = 'AerialToggle',
  keys = {
    { '<leader>o', '<cmd>AerialToggle!<CR>', desc = 'Toggle document outline' },
  },
  dependencies = {
    'nvim-treesitter/nvim-treesitter',
    'nvim-tree/nvim-web-devicons',
  },
  -- No symbol motions for now: { and } stay Neovim's paragraph motions.
  -- :AerialPrev and :AerialNext remain available as commands.
  opts = {},
}
