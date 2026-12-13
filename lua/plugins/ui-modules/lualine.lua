return {
  'nvim-lualine/lualine.nvim',
  dependencies = { 'nvim-tree/nvim-web-devicons' },
  config = function()
    -- Catppuccin Mocha palette
    local catppuccin_mocha = {
      blue = '#89b4fa',
      green = '#a6e3a1',
      mauve = '#cba6f7',
      yellow = '#f9e2af',
      red = '#f38ba8',
      peach = '#fab387',
      teal = '#94e2d5',
      overlay0 = '#6c7086',
    }

    -- The recoloured Catppuccin themes bring their own palettes; every other theme uses Catppuccin Mocha's.
    local recoloured_themes = {
      ['mocha-night'] = 'custom.mocha-night',
      ['antarctic-night'] = 'custom.antarctic-night',
    }

    local function palette()
      local module = recoloured_themes[vim.g.colors_name]
      if module then
        return require(module).palette
      end
      return catppuccin_mocha
    end

    local mode_colors = {
      n = 'blue', -- Normal
      i = 'green', -- Insert
      v = 'mauve', -- Visual
      V = 'mauve',
      ['\22'] = 'mauve', -- Ctrl-V
      c = 'yellow', -- Command
      R = 'red', -- Replace
      s = 'peach', -- Select
      S = 'peach',
      t = 'teal', -- Terminal
    }

    local function mode_circle()
      return '●'
    end

    local function mode_color()
      local m = vim.fn.mode()
      return { fg = palette()[mode_colors[m]] or '#7aa2f7', bg = 'NONE' }
    end

    local function inactive_color()
      return { fg = palette().overlay0 }
    end

    require('lualine').setup {
      options = {
        theme = 'auto',
        globalstatus = false, -- one statusline per window
        component_separators = '',
        section_separators = '',
      },
      sections = {
        lualine_a = { { mode_circle, color = mode_color, padding = { left = 2, right = 1 } } },
        lualine_b = { { 'filename', path = 0, symbols = { modified = ' ●', readonly = ' ', unnamed = '[No Name]' } } },
        lualine_c = {},
        lualine_x = { { 'filetype', icon_only = true, padding = { left = 1, right = 2 } } },
        lualine_y = {},
        lualine_z = {},
      },
      inactive_sections = {
        lualine_a = {},
        lualine_b = { { 'filename', path = 0, color = inactive_color } },
        lualine_c = {},
        lualine_x = { { 'filetype', icon_only = true, color = inactive_color, padding = { left = 1, right = 2 } } },
        lualine_y = {},
        lualine_z = {},
      },
    }
  end,
}
