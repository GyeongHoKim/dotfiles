-- Prefer mise-managed tools over Mason-installed ones
return {
  -- Put Mason's bin at the end of PATH so mise shims win
  { "mason-org/mason.nvim", opts = { PATH = "append" } },
  -- Use gopls from mise (go:golang.org/x/tools/gopls) instead of Mason
  {
    "neovim/nvim-lspconfig",
    opts = { servers = { gopls = { mason = false } } },
  },
}
