-- Kanagawa Wave terminal colors. Named colors live in colors/palette.lua.
local palette = require('colors.palette')

local colorscheme = {
   foreground = palette.fujiWhite,
   background = palette.sumiInk3,
   cursor_bg = palette.oldWhite,
   cursor_border = palette.oldWhite,
   cursor_fg = palette.sumiInk0,
   selection_bg = palette.waveBlue2,
   selection_fg = palette.oldWhite,
   -- stylua: ignore
   ansi = {
      '#090618', -- black
      '#c34043', -- red
      '#76946a', -- green
      '#c0a36e', -- yellow
      '#7e9cd8', -- blue
      '#957fb8', -- magenta/purple
      '#6a9589', -- cyan
      '#c8c093', -- white
   },
   -- stylua: ignore
   brights = {
      '#727169', -- black
      '#e82424', -- red
      '#98bb6c', -- green
      '#e6c384', -- yellow
      '#7fb4ca', -- blue
      '#938aa9', -- magenta/purple
      '#7aa89f', -- cyan
      '#dcd7ba', -- white
   },
   -- Fallbacks for cells that events/tab-title.lua does not color itself
   -- (a tab's very first render, the new-tab button)
   tab_bar = {
      background = 'rgba(0, 0, 0, 0.4)',
      active_tab = {
         bg_color = palette.sumiInk3,
         fg_color = palette.fujiWhite,
      },
      inactive_tab = {
         bg_color = 'rgba(0, 0, 0, 0.4)',
         fg_color = palette.fujiGray,
      },
      inactive_tab_hover = {
         bg_color = palette.sumiInk4,
         fg_color = palette.oldWhite,
      },
      new_tab = {
         bg_color = 'rgba(0, 0, 0, 0.4)',
         fg_color = palette.fujiGray,
      },
      new_tab_hover = {
         bg_color = palette.sumiInk4,
         fg_color = palette.fujiWhite,
         italic = true,
      },
   },
   visual_bell = palette.peachRed,
   indexed = {
      [16] = palette.surimiOrange,
      [17] = palette.peachRed,
   },
   scrollbar_thumb = palette.sumiInk6,
   split = palette.sumiInk6,
   compose_cursor = palette.surimiOrange,
}

return colorscheme
