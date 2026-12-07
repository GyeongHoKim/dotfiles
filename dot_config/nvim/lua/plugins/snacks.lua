return {
  "folke/snacks.nvim",
  opts = {
    picker = {
      sources = {
        explorer = {
          -- the sidebar preset sets min_width = 40, which would override width
          layout = { layout = { width = 30, min_width = 30 } },
        },
      },
    },
  },
}
