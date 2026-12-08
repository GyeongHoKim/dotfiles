-- Ctrl-h/j/k/l moves across Neovim splits and tmux panes alike.
-- The tmux side lives in ~/.tmux.conf. The key mappings are in
-- lua/config/keymaps.lua so they are set after LazyVim's own defaults.
return {
  "smart-splits-nvim/smart-splits.nvim",
  -- Not lazy: on load the plugin marks the tmux pane with @pane-is-vim, which
  -- the tmux bindings need from the moment Neovim starts.
  lazy = false,
  opts = {},
}
