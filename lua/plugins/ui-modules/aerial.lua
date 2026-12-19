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
  opts = {
    -- ]y / [y (sYmbol), next to the ]g / [g syntax-object motions; { and }
    -- stay Neovim's paragraph motions.
    on_attach = function(buffer)
      vim.keymap.set('n', ']y', '<cmd>AerialNext<CR>', { buffer = buffer, desc = 'Next outline symbol' })
      vim.keymap.set('n', '[y', '<cmd>AerialPrev<CR>', { buffer = buffer, desc = 'Previous outline symbol' })
    end,
  },
}
