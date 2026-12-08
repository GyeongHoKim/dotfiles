return {
  {
    "rebelot/kanagawa.nvim",
    opts = {
      -- The terminals run at 80% opacity (or draw a backdrop image), so let
      -- their background show through instead of painting a solid one.
      transparent = true,
      colors = {
        theme = {
          all = {
            -- no separate background behind line numbers and signs
            ui = { bg_gutter = "none" },
          },
        },
      },
    },
  },
  {
    "LazyVim/LazyVim",
    opts = {
      colorscheme = "kanagawa-wave",
    },
  },
}
