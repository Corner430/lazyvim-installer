return {
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      opts.servers = opts.servers or {}
      opts.servers.marksman = {
        mason = true,
        filetypes = { "markdown", "markdown.mdx" },
      }
      return opts
    end,
  },
  -- 禁用 markdownlint-cli2 的 lint 和 format，避免 ENOENT 报错
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters_by_ft = {
        markdown = {},
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters_by_ft = {
        ["markdown"] = { "prettier" },
        ["markdown.mdx"] = { "prettier" },
      },
    },
  },
  -- Markdown 预览：通过服务器 IP 直接在本地浏览器访问
  {
    "iamcco/markdown-preview.nvim",
    opts = function()
      -- 自动取本机 IP（Linux: hostname -I），多台服务器共用同一份配置
      -- macOS 没有 -I 参数会返回空，回退到 127.0.0.1
      local ip = vim.trim(vim.fn.system("hostname -I 2>/dev/null | awk '{print $1}'"))
      if ip == "" then
        ip = "127.0.0.1"
      end
      vim.g.mkdp_open_to_the_world = 1
      vim.g.mkdp_open_ip = ip
      vim.g.mkdp_port = 8888
      vim.g.mkdp_echo_preview_url = 1
      vim.g.mkdp_browser = "echo"
    end,
  },
}
