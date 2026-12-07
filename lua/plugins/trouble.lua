return {
  {
    "folke/trouble.nvim",
    keys = {
      {
        "<leader>cs",
        function()
          local clients = vim.lsp.get_clients({ bufnr = 0 })
          if #clients == 0 then
            vim.notify("No LSP attached. Try <leader>xX for diagnostics or install markdown LSP.", vim.log.levels.WARN)
            return
          end

          local has_symbols = false
          for _, client in ipairs(clients) do
            if client.server_capabilities.documentSymbolProvider then
              has_symbols = true
              break
            end
          end

          if not has_symbols then
            vim.notify("LSP doesn't support symbols. Try <leader>xX for diagnostics instead.", vim.log.levels.WARN)
            return
          end

          vim.cmd("Trouble symbols toggle")
        end,
        desc = "Symbols (Trouble)",
      },
    },
  },
}
