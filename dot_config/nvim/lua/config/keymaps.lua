-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here
vim.keymap.set("i", "jj", "<Esc>", { desc = "Exit insert mode" })
vim.keymap.set("n", "<M-[>", "<cmd>vertical resize -5<cr>", { desc = "Decrease window width" })
vim.keymap.set("n", "<M-]>", "<cmd>vertical resize +5<cr>", { desc = "Increase window width" })

-- Move across Neovim splits, continuing into the neighbouring tmux pane at the edge
local function smart_move(direction)
  return function()
    require("smart-splits")["move_cursor_" .. direction]()
  end
end
vim.keymap.set("n", "<C-h>", smart_move("left"), { desc = "Go to Left Window / tmux Pane" })
vim.keymap.set("n", "<C-j>", smart_move("down"), { desc = "Go to Lower Window / tmux Pane" })
vim.keymap.set("n", "<C-k>", smart_move("up"), { desc = "Go to Upper Window / tmux Pane" })
vim.keymap.set("n", "<C-l>", smart_move("right"), { desc = "Go to Right Window / tmux Pane" })
