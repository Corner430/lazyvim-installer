return {
  "kawre/leetcode.nvim",
  build = ":TSUpdate html", -- 需要 nvim-treesitter 才能使用
  dependencies = {
    "nvim-lua/plenary.nvim",
    "MunifTanjim/nui.nvim",
  },
  cmd = "Leet", -- 懒加载：通过 :Leet 命令启动
  opts = {
    lang = "cpp", -- 默认语言，可选: cpp, java, python, python3, javascript, typescript, golang 等
    cn = {
      enabled = true, -- 使用力扣中国站 (leetcode.cn)
    },
    storage = {
      home = vim.fn.stdpath("data") .. "/leetcode",
    },
  },
}
