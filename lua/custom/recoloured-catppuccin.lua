-- =============================================================================
-- Recoloured Catppuccin — Catppuccin's highlight groups with another palette
-- =============================================================================

local recoloured_catppuccin = {}

-- Every palette made with `new`, by colour scheme name, for lualine's colours.
recoloured_catppuccin.palettes = {}

-- Catppuccin builds highlight groups and its lualine theme from its options.
-- The flavour's overrides are swapped for the palette only while a builder
-- runs, so Catppuccin's own schemes and their compiled cache stay untouched.
-- Dark palettes stand in for Mocha, light ones for Latte.
local function with_palette(palette, flavour, builder)
  local catppuccin = require 'catppuccin'
  local options = catppuccin.options
  local overrides, active_flavour = options.color_overrides[flavour], catppuccin.flavour
  options.color_overrides[flavour], catppuccin.flavour = palette, flavour
  local succeeded, result = pcall(builder, flavour)
  options.color_overrides[flavour], catppuccin.flavour = overrides, active_flavour
  if not succeeded then
    error(result, 0)
  end
  return result, options
end

-- Mirrors catppuccin.lib.compiler, applying the groups directly.
local function load(name, palette, background)
  local flavour = background == 'light' and 'latte' or 'mocha'
  local theme, options = with_palette(palette, flavour, require('catppuccin.lib.mapper').apply)
  vim.o.termguicolors = true
  if vim.g.colors_name then
    vim.cmd 'highlight clear'
  end
  vim.o.background = background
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
-- `options.background` is 'dark' (the default) or 'light'.
function recoloured_catppuccin.new(name, palette, options)
  local background = options and options.background or 'dark'
  local flavour = background == 'light' and 'latte' or 'mocha'
  recoloured_catppuccin.palettes[name] = palette
  return {
    palette = palette,
    load = function()
      load(name, palette, background)
    end,
    lualine_theme = function()
      return (with_palette(palette, flavour, require 'catppuccin.utils.lualine'))
    end,
  }
end

return recoloured_catppuccin
