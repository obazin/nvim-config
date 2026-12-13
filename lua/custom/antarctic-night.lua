-- =============================================================================
-- Antarctic Night — Catppuccin Mocha recoloured to match Rex's Antarctic Night theme
-- =============================================================================

-- Rex reads theme colours and the colours Neovim sends as Display P3, so these
-- are the hex values from Rex's theme settings, unchanged. Base, text,
-- surface1, surface2, subtexts, rosewater (the cursor) and the six terminal
-- accents come straight from there. Flamingo, maroon, peach, mauve, sky,
-- sapphire and lavender take the hue shift, saturation ratio and lightness
-- change of the two terminal accents on either side of them in Catppuccin
-- Mocha's hue circle. Overlays are spaced between surface2 and subtext0,
-- surface0 sits halfway between base and surface1, and mantle and crust are
-- darkened from the base by the same lightness steps as in Catppuccin Mocha.
return require('custom.recoloured-catppuccin').new('antarctic-night', {
  rosewater = '#f0e4d8',
  flamingo = '#efcdcc',
  pink = '#f0c6e2',
  mauve = '#cba8f3',
  red = '#ee8ea8',
  maroon = '#e7a1ab',
  peach = '#f4ba87',
  yellow = '#f4e7ab',
  green = '#a3e8a1',
  teal = '#91e7d1',
  sky = '#85e6ee',
  sapphire = '#70d0ef',
  blue = '#86b8fa',
  lavender = '#b2bffd',
  text = '#b4c9eb',
  subtext1 = '#b6c6da',
  subtext0 = '#a3b0c8',
  overlay2 = '#909bb2',
  overlay1 = '#7c869c',
  overlay0 = '#697286',
  surface2 = '#565d70',
  surface1 = '#44485a',
  surface0 = '#303444',
  base = '#1d1f2e',
  mantle = '#171925',
  crust = '#11121a',
})
