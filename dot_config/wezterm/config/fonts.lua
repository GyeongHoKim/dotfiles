local wezterm = require('wezterm')
local platform = require('utils.platform')

-- local font_family = 'Maple Mono NF'
local font_family = 'JetBrainsMono Nerd Font'
-- local font_family = 'CartographCF Nerd Font'

-- JetBrainsMono has no Hangul glyphs, so Korean text needs a fallback font.
local hangul_font_family = 'D2Coding'

local font_size = 16

---WezTerm warns about every configured font it cannot load, so the fallback is
---only listed on machines where the font files are present.
---@param file_prefix string
---@return boolean
local function font_installed(file_prefix)
   local dirs
   if platform.is_win then
      dirs = {
         (os.getenv('LOCALAPPDATA') or '') .. '/Microsoft/Windows/Fonts',
         (os.getenv('WINDIR') or 'C:/Windows') .. '/Fonts',
      }
   elseif platform.is_mac then
      dirs = { wezterm.home_dir .. '/Library/Fonts', '/Library/Fonts' }
   else
      dirs = {
         wezterm.home_dir .. '/.fonts',
         wezterm.home_dir .. '/.local/share/fonts',
         '/usr/share/fonts',
         '/usr/local/share/fonts',
      }
   end

   for _, dir in ipairs(dirs) do
      for _, pattern in ipairs({ '/' .. file_prefix .. '*', '/**/' .. file_prefix .. '*' }) do
         if #wezterm.glob(dir .. pattern) > 0 then
            return true
         end
      end
   end
   return false
end

---`wezterm.glob` cannot run while a module is being required, so the options
---are built by a function that wezterm.lua calls from its top level.
---@return table
return function()
   local fonts = { { family = font_family, weight = 'Medium' } }
   if font_installed(hangul_font_family) then
      table.insert(fonts, { family = hangul_font_family })
   end

   return {
      font = wezterm.font_with_fallback(fonts),
      font_size = font_size,

      --ref: https://wezfurlong.org/wezterm/config/lua/config/freetype_pcf_long_family_names.html#why-doesnt-wezterm-use-the-distro-freetype-or-match-its-configuration
      freetype_load_target = 'Normal', ---@type 'Normal'|'Light'|'Mono'|'HorizontalLcd'
      freetype_render_target = 'Normal', ---@type 'Normal'|'Light'|'Mono'|'HorizontalLcd'
   }
end
