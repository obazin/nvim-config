-- =============================================================================
-- Mocha Night — Catppuccin Mocha recoloured to match Rex's mocha-night theme
-- =============================================================================

-- Base, text, surfaces, subtexts, rosewater and the six terminal accents come
-- straight from ~/.config/rex/themes/mocha-night. The other Catppuccin colours
-- follow the same shift: accents 25% more saturated, overlays 10% more
-- saturated, and mantle and crust darkened from the purple base by the same
-- lightness steps as in Catppuccin Mocha.
return require('custom.recoloured-catppuccin').new('mocha-night', {
  rosewater = '#f8deda',
  flamingo = '#f7c8c8',
  pink = '#fdbceb',
  mauve = '#ca9eff',
  red = '#ff81a6',
  maroon = '#f497a6',
  peach = '#ffb282',
  yellow = '#ffe2a3',
  green = '#9cea95',
  teal = '#83e9d9',
  sky = '#7de4f7',
  sapphire = '#65cdfb',
  blue = '#86b4ff',
  lavender = '#b3bdff',
  text = '#d1d5f0',
  subtext1 = '#b8c1e0',
  subtext0 = '#a4acca',
  overlay2 = '#9198b4',
  overlay1 = '#7e839d',
  overlay0 = '#6b6f87',
  surface2 = '#5e617a',
  surface1 = '#4b4d64',
  surface0 = '#36384e',
  base = '#1e0f2c',
  mantle = '#160b21',
  crust = '#0e0714',
})
