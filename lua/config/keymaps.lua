-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

local map = vim.keymap.set

-- jj 退出插入模式(博客 5.1)：右手食指连按两下，比够 Esc 方便
map("i", "jj", "<ESC>", { desc = "Escape insert with jj" })

-- localleader(默认 \) + WASD 调整窗口大小(博客 5.2)
-- 替代 LazyVim 默认的 Ctrl+方向键，避开 macOS Mission Control 快捷键冲突
map("n", "<localleader>w", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<localleader>s", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<localleader>a", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })
map("n", "<localleader>d", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
