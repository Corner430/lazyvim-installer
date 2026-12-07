-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

-- 系统剪贴板
-- 本地（无 SSH）：直接走系统剪贴板，yy 即进 pbcopy / 桌面剪贴板
-- SSH 远程：留空，交给 lua/plugins/osc52.lua 的 TextYankPost 发 OSC52 序列，
--           由你本地的终端模拟器去设置剪贴板（远程 nvim 拿不到本地剪贴板）
if not vim.env.SSH_CONNECTION then
  vim.opt.clipboard = "unnamedplus"
end
