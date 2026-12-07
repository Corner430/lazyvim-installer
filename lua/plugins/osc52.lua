return {
  {
    "ojroques/nvim-osc52",
    config = function()
      local osc52 = require("osc52")
      osc52.setup({
        max_length = 0,
        silent = true,
        trim = false,
      })

      -- 自定义 OSC52 发送：通过 tmux client tty 直接写入
      -- 解决 nvim stderr 在 tmux 中不连接终端 pty 的问题
      local function send_osc52(text)
        local b64 = require("osc52.base64").enc(text)
        local seq = string.format("\027]52;c;%s\007", b64)

        -- 优先通过 tmux client tty 发送
        if os.getenv("TMUX") then
          local handle = io.popen("tmux list-clients -F '#{client_tty}' 2>/dev/null")
          if handle then
            local ttys = handle:read("*a")
            handle:close()
            for tty in ttys:gmatch("[^\n]+") do
              local f = io.open(tty, "w")
              if f then
                f:write(seq)
                f:close()
                return
              end
            end
          end
        end

        -- fallback: 插件默认方式
        osc52.copy(text)
      end

      vim.api.nvim_create_autocmd("TextYankPost", {
        callback = function()
          if vim.v.event.operator == "y" then
            local reg = vim.v.event.regname
            local text = vim.fn.getreg(reg)
            if text and #text > 0 then
              send_osc52(text)
            end
          end
        end,
      })
    end,
  },
}
