-- 显式禁用的 LazyVim 默认插件
-- 放在这里而不是改 LazyVim 本体，升级时不会冲突
return {
  -- 只用 tokyonight（当前主题 tokyonight-moon），catppuccin 是重复的备选主题
  { "catppuccin/nvim", enabled = false },

  -- 自动闭合 HTML/XML 标签，只在写前端模板时有用
  { "windwp/nvim-ts-autotag", enabled = false },

  -- 会话恢复：不习惯用 nvim 的 session 功能，保持每次干净启动
  { "folke/persistence.nvim", enabled = false },

  -- 跨文件批量搜索替换：日常用 snacks 的 grep / <leader>f 足够
  { "MagicDuck/grug-far.nvim", enabled = false },

  -- Python 虚拟环境切换：当前都是单环境，需要时删掉这行重新 :Lazy sync 即可恢复
  { "linux-cultist/venv-selector.nvim", enabled = false },
}
