-- The telescope extra already maps the common pickers (<leader>ff, <leader>sg, <leader>ss, ...).
-- Only keymaps that LazyVim does not provide are added here.
return {
  "nvim-telescope/telescope.nvim",
  keys = {
    {
      "<leader>fi",
      function()
        LazyVim.pick("files", { no_ignore = true })()
      end,
      desc = "Find Files (incl. ignored)",
    },
    { "<leader>gR", "<cmd>Telescope git_branches<cr>", desc = "Branches" },
  },
}
