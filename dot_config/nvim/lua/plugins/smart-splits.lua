-- Ctrl-h/j/k/l moves across Neovim splits and tmux panes alike.
-- The tmux side lives in ~/.tmux.conf. The key mappings are in
-- lua/config/keymaps.lua so they are set after LazyVim's own defaults.
return {
  "smart-splits-nvim/smart-splits.nvim",
  -- Since v3 the core plugin has no tmux support of its own
  dependencies = {
    { "smart-splits-nvim/backend-tmux", main = "smart-splits-backend-tmux" },
  },
  -- Not lazy: on load the backend marks the tmux pane with @pane-is-vim, which
  -- the tmux bindings need from the moment Neovim starts.
  lazy = false,
  opts = {
    mux = {
      backend = "smart-splits-backend-tmux",
      -- Neovim also runs outside tmux, where a warning on every start is noise
      warn_if_unusable = false,
    },
  },
}
