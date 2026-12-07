-- 调整 LazyVim (snacks.nvim) 底部终端的默认高度
-- Ctrl+/ 打开的终端会按这里的 height 设置弹出
return {
  "folke/snacks.nvim",
  opts = {
    terminal = {
      win = {
        -- height: 小数=屏幕比例(0.4=40%高)，整数=固定行数(如 20)
        height = 0.4,
        -- position 保持底部弹出(默认就是 bottom，这里显式写出方便你以后改)
        position = "bottom",
      },
    },
  },
}
