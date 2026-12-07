# LazyVim 配置

![banner](assets/images/banner.png)

> 仓库即配置：clone 到 `~/.config/nvim` 就能用

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![Platform](https://img.shields.io/badge/platform-Linux%20%7C%20macOS-blue.svg)](https://github.com/LazyVim/LazyVim)

## 这是什么

这个仓库**本身就是一份完整的 Neovim / LazyVim 配置**，不是"装完就丢"的脚手架。

- 仓库根目录 = `~/.config/nvim`
- 插件版本由 `lazy-lock.json` 锁定，换机器能装到**完全一样**的插件集合
- 附带 `install-lazyvim.sh` 负责装系统依赖（Neovim、ripgrep、fzf、Nerd Font 等）

## 快速开始

```bash
# 新机器：直接克隆到配置目录
git clone git@github.com:Corner430/lazyvim-installer.git ~/.config/nvim

# 首次启动，lazy.nvim 会按 lazy-lock.json 自动装插件
nvim
```

Mason 管理的 LSP（gopls、clangd、pyright 等）会在首次打开对应文件类型时自动安装。

如果还想装系统依赖（Neovim 本体、ripgrep、fzf、fd、Nerd Font），再跑一遍安装脚本：

```bash
chmod +x ~/.config/nvim/install-lazyvim.sh
~/.config/nvim/install-lazyvim.sh
```

手动安装请参考 [LazyVim-Installation-Guide.md](./LazyVim-Installation-Guide.md)。

## 多机同步

配置已经在 git 里，同步就是普通的 pull：

```bash
# 在一台机器上改完并推送
cd ~/.config/nvim
git add -A && git commit -m "tweak: ..." && git push

# 其他机器拉取
cd ~/.config/nvim && git pull
```

`lazy-lock.json` 有变化时，拉取后进入 nvim 执行 `:Lazy restore` 把插件对齐到锁定的版本。

**不会进仓库的东西**（见 `.gitignore`）：

| 路径 | 原因 |
|------|------|
| `pack/` | 手动安装的插件，可能含数百 MB 二进制 |
| `~/.local/share/nvim` | lazy.nvim 的插件目录，按 lock 文件自动重建 |

## 预装插件

![组件关系](assets/images/components.png)

通过 `lazyvim.json` 启用的 Lazy Extras（共 17 个，绝大多数带 `recommended` 守卫，
只有打开对应类型的项目才会真正加载）：

| 分类 | Extra | 说明 |
|------|------|------|
| AI | `ai.claudecode` | Neovim 内接 Claude Code（`<leader>ac`） |
| 编码 | `coding.mini-surround` | 括号/引号包围操作 |
| 编码 | `coding.yanky` | 增强复制粘贴（yank ring） |
| 调试 | `dap.core` | DAP 调试框架 |
| 编辑器 | `editor.inc-rename` | 实时重命名预览 |
| 语言 | `lang.clangd` | C/C++（clangd LSP） |
| 语言 | `lang.cmake` | CMake |
| 语言 | `lang.go` | Go（gopls + goimports + gofumpt + delve） |
| 语言 | `lang.java` | Java（jdtls） |
| 语言 | `lang.json` | JSON |
| 语言 | `lang.markdown` | Markdown（marksman LSP） |
| 语言 | `lang.python` | Python（pyright + ruff + debugpy） |
| 语言 | `lang.sql` | SQL（dadbod） |
| 语言 | `lang.tailwind` | Tailwind CSS 类名补全 |
| 语言 | `lang.toml` | TOML |
| 语言 | `lang.typescript` | TypeScript / JavaScript |
| UI | `ui.treesitter-context` | 顶部显示当前函数/类名 |

## 自定义配置

| 文件 | 用途 |
|------|------|
| `lua/config/options.lua` | vim 选项 |
| `lua/config/keymaps.lua` | 快捷键（`jj` 退出插入、`<localleader>wasd` 调窗口） |
| `lua/config/autocmds.lua` | 自动命令（含 Neovim 0.13-dev 的 `vim.hl.hl_op` 兼容修复） |
| `lua/plugins/*.lua` | 插件配置，放多个文件由 lazy.nvim 自动合并 |

## SSH 剪贴板互通

`lua/plugins/osc52.lua` 让远程 nvim 的 `yy` 能同步到你**本地**的剪贴板。

原理分两层：

1. **本地（无 SSH）**：`lua/config/options.lua` 设 `clipboard = "unnamedplus"`，直接走系统剪贴板
2. **SSH 远程**：远程 nvim 拿不到你本地的剪贴板，所以用 [nvim-osc52](https://github.com/ojroques/nvim-osc52)
   发送 OSC52 转义序列，由你本地的终端模拟器去设置剪贴板

在 tmux 里还额外处理了一个坑：nvim 的 stderr 不连终端 pty，标准 OSC52 发不出去，
所以配置改为通过 `tmux list-clients` 拿到 client tty 直接写入。

**需要你的本地终端支持 OSC52：**
- iTerm2、WezTerm、Alacritty、Windows Terminal、kitty
- macOS Terminal.app **不支持**
- tmux 需在 `~/.tmux.conf` 添加 `set -g allow-passthrough on`（tmux 3.3+）

## Markdown 远程预览

`lua/plugins/markdown.lua` 配置了 markdown-preview.nvim 的远程访问：

1. 在 nvim 中打开 Markdown 文件
2. 执行 `:MarkdownPreview`
3. 在本地浏览器访问 `http://<服务器IP>:8888`

> 端口在 `markdown.lua` 里改；确保服务器防火墙放行。

## 安装脚本的安全性

`install-lazyvim.sh` v4.0.0 起是**非破坏性**的：

| 场景 | 行为 |
|------|------|
| 已有本仓库的 git 克隆 | `git pull` 增量更新 |
| 已有配置但不是 git 仓库 | **中止**，不做任何修改，提示用 `--force` |
| `--force` | 备份到 `~/.config/nvim.bak.<时间戳>` 后再安装 |
| 任何情况 | **不删除** `~/.local/share/nvim` |

> 旧版（v3.x）会 `rm -rf ~/.local/share/nvim` 再 clone 一个空 starter，
> 在已配置的机器上运行会丢掉全部配置和插件。v4 已修正。

## 已知问题

### GLIBC 兼容性

部分 Linux 发行版（如 TencentOS、CentOS 8 等）的 GLIBC 版本低于 2.39，Mason 预编译的 `tree-sitter CLI` 会报错：

```
tree-sitter: /lib64/libc.so.6: version `GLIBC_2.39' not found
```

安装脚本会自动检测 GLIBC 版本，在低版本系统上通过 Rust 从源码编译 tree-sitter CLI。

## 系统要求

| 要求 | 最低版本 |
|------|----------|
| Neovim | >= 0.10.0（本配置在 0.12 / 0.13-dev 上验证过） |
| Git | >= 2.19.0 |
| 终端 | 支持真彩色 |

推荐工具（脚本会自动安装）：Nerd Font、ripgrep、fzf、fd、lazygit、C 编译器

**语言运行时（按需安装）：**

| 语言 | 要求 | 说明 |
|------|------|------|
| C/C++ | gcc 或 clang | clangd |
| Python | python3 | pyright + ruff |
| Go | go >= 1.21 | gopls |
| Java | JDK >= 11 | jdtls（首次打开 .java 自动下载，约 300MB） |
| TypeScript | Node.js >= 18 | vtsls |

## 项目结构

```
lazyvim-installer/            # = ~/.config/nvim
├── init.lua                     # 入口
├── lazyvim.json                 # 启用的 Lazy Extras
├── lazy-lock.json               # 插件版本锁（必须提交）
├── lua/
│   ├── config/                  # options / keymaps / autocmds / lazy
│   └── plugins/                 # 插件配置
├── install-lazyvim.sh           # 系统依赖安装脚本（非破坏性）
├── check-system.sh              # 环境检查
├── LazyVim-Installation-Guide.md
└── README.md
```

## 安装后验证

```bash
chmod +x check-system.sh
./check-system.sh
```

## 许可证

MIT License - 详见 [LICENSE](LICENSE)。

## 致谢

- [LazyVim](https://github.com/LazyVim/LazyVim)
- [Neovim](https://neovim.io/)
- [Nerd Fonts](https://www.nerdfonts.com/)
