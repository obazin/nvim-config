-- =============================================================================
-- Recoloured Catppuccin — Catppuccin Mocha's highlight groups with another palette
-- =============================================================================

local recoloured_catppuccin = {}

-- Catppuccin builds highlight groups and its lualine theme from its options.
-- The Mocha overrides are swapped for the palette only while a builder runs,
-- so catppuccin-mocha and its compiled cache stay untouched.
local function with_palette(palette, builder)
  local catppuccin = require 'catppuccin'
  local options = catppuccin.options
  local overrides, flavour = options.color_overrides.mocha, catppuccin.flavour
  options.color_overrides.mocha, catppuccin.flavour = palette, 'mocha'
  local succeeded, result = pcall(builder, 'mocha')
  options.color_overrides.mocha, catppuccin.flavour = overrides, flavour
  if not succeeded then
    error(result, 0)
  end
  return result, options
end

-- Mirrors catppuccin.lib.compiler, applying the groups directly.
local function load(name, palette)
  local theme, options = with_palette(palette, require('catppuccin.lib.mapper').apply)
  vim.o.termguicolors = true
  if vim.g.colors_name then
    vim.cmd 'highlight clear'
  end
  vim.o.background = 'dark'
  vim.g.colors_name = name

  if options.term_colors == true then
    for terminal_name, color in pairs(theme.terminal) do
      vim.g[terminal_name] = color
    end
  end

  local groups = vim.tbl_deep_extend('keep', theme.custom_highlights, theme.integrations, theme.syntax, theme.editor)
  for group, color in pairs(groups) do
    for _, style in pairs(color.style or {}) do
      color[style] = true
      if
        (options.no_italic and style == 'italic')
        or (options.no_bold and style == 'bold')
        or (options.no_underline and style == 'underline')
      then
        color[style] = false
      end
    end
    color.style = nil
    if color.link and theme.custom_highlights[group] and not theme.custom_highlights[group].link then
      color.link = nil
    end
    vim.api.nvim_set_hl(0, group, color)
  end
end

-- A colour scheme named `name`: `load()` applies it, `lualine_theme()` returns
-- Catppuccin's lualine theme in its colours, for lualine's `auto` theme.
function recoloured_catppuccin.new(name, palette)
  return {
    palette = palette,
    load = function()
      load(name, palette)
    end,
    lualine_theme = function()
      return (with_palette(palette, require 'catppuccin.utils.lualine'))
    end,
  }
end

return recoloured_catppuccin
