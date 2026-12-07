#!/bin/bash

# LazyVim 自动安装脚本
# 支持 Linux 和 macOS 系统
# 作者: Corner
# 版本: 4.0.0
#
# 用法:
#   ./install-lazyvim.sh           # 安全模式：已有配置绝不覆盖
#   ./install-lazyvim.sh --force   # 覆盖已有配置（会先备份）
#   ./install-lazyvim.sh --help

set -e  # 遇到错误立即退出

# 本仓库即配置仓库，安装时从这里克隆
REPO_URL="${LAZYVIM_REPO_URL:-git@github.com:Corner430/lazyvim-installer.git}"

# 默认安全模式：不覆盖已有配置
FORCE=0

for arg in "$@"; do
    case "$arg" in
        --force) FORCE=1 ;;
        --help|-h)
            echo "LazyVim 安装脚本 v4.0.0"
            echo
            echo "用法: $0 [选项]"
            echo
            echo "  (无选项)   安装或更新配置；已有非本仓库配置时中止，不做任何修改"
            echo "  --force    覆盖已有配置（会先备份到 ~/.config/nvim.bak.<时间戳>）"
            echo "  --help     显示本帮助"
            echo
            echo "环境变量:"
            echo "  LAZYVIM_REPO_URL  覆盖默认仓库地址"
            echo "                    (默认 git@github.com:Corner430/lazyvim-installer.git)"
            echo
            echo "说明: 本脚本不会删除 ~/.local/share/nvim。插件由 lazy.nvim"
            echo "      按 lazy-lock.json 精确恢复，首次启动会自动下载。"
            exit 0
            ;;
        *)
            echo "未知参数: $arg（用 --help 查看用法）" >&2
            exit 1
            ;;
    esac
done

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 日志函数
log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

log_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检测操作系统
detect_os() {
    if [[ "$OSTYPE" == "linux-gnu"* ]]; then
        echo "linux"
    elif [[ "$OSTYPE" == "darwin"* ]]; then
        echo "macos"
    else
        log_error "不支持的操作系统: $OSTYPE"
        exit 1
    fi
}

# 检测包管理器
detect_package_manager() {
    if command -v apt &> /dev/null; then
        echo "apt"
    elif command -v yum &> /dev/null; then
        echo "yum"
    elif command -v dnf &> /dev/null; then
        echo "dnf"
    elif command -v brew &> /dev/null; then
        echo "brew"
    else
        log_error "未找到支持的包管理器"
        exit 1
    fi
}

# 检查是否需要 sudo
need_sudo() {
    if [[ $EUID -eq 0 ]]; then
        echo ""
    else
        echo "sudo"
    fi
}

# 获取系统 GLIBC 版本
get_glibc_version() {
    ldd --version 2>&1 | head -n1 | grep -oE '[0-9]+\.[0-9]+$' || echo "0.0"
}

# 版本比较: 返回 0 表示 $1 >= $2
version_gte() {
    local IFS='.'
    read -ra V1 <<< "$1"
    read -ra V2 <<< "$2"
    for i in "${!V2[@]}"; do
        local v1=${V1[$i]:-0}
        local v2=${V2[$i]:-0}
        if (( 10#$v1 > 10#$v2 )); then return 0; fi
        if (( 10#$v1 < 10#$v2 )); then return 1; fi
    done
    return 0
}

# 安装 ripgrep
install_ripgrep() {
    if command -v rg &> /dev/null; then
        log_success "ripgrep 已安装"
        return 0
    fi

    local SUDO=$(need_sudo)
    log_info "正在安装 ripgrep..."

    cd /tmp
    wget -O ripgrep.tar.gz https://github.com/BurntSushi/ripgrep/releases/download/14.1.0/ripgrep-14.1.0-x86_64-unknown-linux-musl.tar.gz
    tar -xzf ripgrep.tar.gz
    $SUDO cp ripgrep-14.1.0-x86_64-unknown-linux-musl/rg /usr/local/bin/
    rm -rf ripgrep.tar.gz ripgrep-14.1.0-x86_64-unknown-linux-musl
    cd - > /dev/null

    log_success "ripgrep 安装完成"
}

# 安装 fzf
install_fzf() {
    if command -v fzf &> /dev/null; then
        log_success "fzf 已安装"
        return 0
    fi

    log_info "正在安装 fzf..."

    git clone --depth 1 https://github.com/junegunn/fzf.git ~/.fzf
    ~/.fzf/install --bin

    local SUDO=$(need_sudo)
    $SUDO cp ~/.fzf/bin/fzf /usr/local/bin/

    log_success "fzf 安装完成"
}

# 安装 fd
install_fd() {
    if command -v fd &> /dev/null; then
        log_success "fd 已安装"
        return 0
    fi

    local SUDO=$(need_sudo)
    log_info "正在安装 fd..."

    cd /tmp
    wget -O fd.tar.gz https://github.com/sharkdp/fd/releases/download/v9.0.0/fd-v9.0.0-x86_64-unknown-linux-musl.tar.gz
    tar -xzf fd.tar.gz
    $SUDO cp fd-v9.0.0-x86_64-unknown-linux-musl/fd /usr/local/bin/
    rm -rf fd.tar.gz fd-v9.0.0-x86_64-unknown-linux-musl
    cd - > /dev/null

    log_success "fd 安装完成"
}

# 安装基础依赖 (Linux)
install_linux_deps() {
    local pkg_manager=$1
    local SUDO=$(need_sudo)

    log_info "正在安装基础依赖..."

    case $pkg_manager in
        "apt")
            $SUDO apt update
            $SUDO apt install -y git cmake ninja-build gettext curl unzip build-essential wget libicu-dev
            # 尝试安装，如果失败则从源码安装
            $SUDO apt install -y ripgrep fzf fd-find || true
            ;;
        "yum"|"dnf")
            $SUDO $pkg_manager update -y
            $SUDO $pkg_manager install -y git cmake ninja-build gettext curl unzip gcc gcc-c++ make wget tar gzip fontconfig libicu
            # 尝试安装，如果失败则从源码安装
            $SUDO $pkg_manager install -y ripgrep fzf fd-find 2>/dev/null || true
            ;;
    esac

    # 安装可能缺失的工具
    install_ripgrep
    install_fzf
    install_fd

    # 安装 lazygit
    log_info "正在安装 lazygit..."
    if ! command -v lazygit &> /dev/null; then
        cd /tmp
        wget -O lazygit.tar.gz https://github.com/jesseduffield/lazygit/releases/download/v0.42.0/lazygit_0.42.0_Linux_x86_64.tar.gz
        tar -xzf lazygit.tar.gz
        $SUDO mv lazygit /usr/local/bin/
        rm lazygit.tar.gz
        cd - > /dev/null
        log_success "lazygit 安装完成"
    else
        log_success "lazygit 已安装"
    fi

    log_success "基础依赖安装完成"
}

# 安装基础依赖 (macOS)
install_macos_deps() {
    log_info "正在安装基础依赖..."

    # 检查是否安装了 Homebrew
    if ! command -v brew &> /dev/null; then
        log_info "正在安装 Homebrew..."
        /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    fi

    # 安装基础工具
    brew install neovim git curl fzf ripgrep fd lazygit

    # 安装 Xcode 命令行工具
    if ! command -v clang &> /dev/null; then
        log_info "正在安装 Xcode 命令行工具..."
        xcode-select --install
    fi

    log_success "基础依赖安装完成"
}

# 编译安装 Neovim (Linux)
install_neovim_linux() {
    local SUDO=$(need_sudo)

    log_info "正在编译安装 Neovim..."

    # 检查是否已经安装了足够新的版本
    if command -v nvim &> /dev/null; then
        local version=$(nvim --version | head -n1 | grep -o 'v[0-9]\+\.[0-9]\+')
        local major=$(echo $version | cut -d. -f1 | tr -d 'v')
        local minor=$(echo $version | cut -d. -f2)

        if [[ $major -gt 0 ]] || [[ $major -eq 0 && $minor -ge 9 ]]; then
            log_success "Neovim 版本已满足要求: $version"
            return 0
        fi
    fi

    # 克隆并编译 Neovim
    cd /tmp
    git clone https://github.com/neovim/neovim.git
    cd neovim

    make CMAKE_BUILD_TYPE=RelWithDebInfo
    $SUDO make install

    cd ..
    rm -rf neovim

    log_success "Neovim 安装完成"
}

# 安装 tree-sitter CLI（处理 GLIBC 兼容性）
install_tree_sitter_cli() {
    if command -v tree-sitter &> /dev/null; then
        log_success "tree-sitter CLI 已安装: $(tree-sitter --version 2>/dev/null || echo 'unknown')"
        return 0
    fi

    local SUDO=$(need_sudo)
    local glibc_version=$(get_glibc_version)

    if version_gte "$glibc_version" "2.39"; then
        log_info "GLIBC $glibc_version >= 2.39，Mason 会自动安装 tree-sitter CLI"
        return 0
    fi

    log_warning "GLIBC $glibc_version < 2.39，预编译 tree-sitter CLI 不兼容"
    log_info "正在通过 Rust 从源码编译 tree-sitter CLI..."

    # 安装 Rust（如果未安装）
    if ! command -v cargo &> /dev/null; then
        log_info "正在安装 Rust..."
        curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
        source "$HOME/.cargo/env"
    fi

    # 通过 cargo 编译安装
    cargo install tree-sitter-cli

    # 复制到系统路径
    $SUDO ln -sf "$HOME/.cargo/bin/tree-sitter" /usr/local/bin/tree-sitter

    log_success "tree-sitter CLI 编译安装完成: $(tree-sitter --version)"
}

# 安装 Nerd Font (Linux)
install_nerd_font_linux() {
    log_info "正在安装 Nerd Font..."

    mkdir -p ~/.local/share/fonts

    cd ~
    wget -O CascadiaCode.zip https://github.com/ryanoasis/nerd-fonts/releases/download/v3.1.1/CascadiaCode.zip
    unzip -o CascadiaCode.zip -d ~/.local/share/fonts/
    rm CascadiaCode.zip

    # 刷新字体缓存（如果 fc-cache 可用）
    if command -v fc-cache &> /dev/null; then
        fc-cache -fv
    else
        log_warning "fc-cache 不可用，字体可能需要重启终端后才能生效"
    fi

    log_success "Nerd Font 安装完成"
}

# 安装 Nerd Font (macOS)
install_nerd_font_macos() {
    log_info "正在安装 Nerd Font..."

    brew tap homebrew/cask-fonts
    brew install --cask font-caskaydia-cove-nerd-font

    log_success "Nerd Font 安装完成"
}

# 安装 / 更新 LazyVim 配置
# 本仓库本身就是一份完整的 nvim 配置（仓库即配置），所以这里只做两件事：
#   1. 新机器：克隆到 ~/.config/nvim
#   2. 老机器：git pull 增量更新
# 绝不删除 ~/.local/share/nvim —— 插件由 lazy.nvim 按 lazy-lock.json 精确恢复
install_lazyvim() {
    log_info "正在安装 LazyVim 配置..."

    if [[ -d ~/.config/nvim/.git ]]; then
        log_info "检测到已有配置仓库，执行 git pull 更新..."
        if git -C ~/.config/nvim pull --ff-only; then
            log_success "配置已更新"
        else
            log_warning "git pull 失败（可能存在本地改动或冲突），已跳过更新。"
            log_warning "脚本不会删除你的配置，请手动处理冲突。"
        fi
        return 0
    fi

    if [[ -d ~/.config/nvim ]]; then
        if [[ "$FORCE" != "1" ]]; then
            log_error "检测到 ~/.config/nvim 已存在，但不是本仓库的 git 克隆。"
            log_error "为避免覆盖你的配置，安装已中止。"
            echo
            echo "  想保留现有配置：把本仓库 clone 到别处，手动参考 lua/ 目录。"
            echo "  确实要覆盖：先自行备份，然后加 --force 重跑："
            echo "      ./install-lazyvim.sh --force"
            echo
            exit 1
        fi
        local backup=~/.config/nvim.bak.$(date +%Y%m%d_%H%M%S)
        log_warning "--force 已指定，正在备份现有配置到 $backup"
        mv ~/.config/nvim "$backup"
    fi

    git clone "${REPO_URL}" ~/.config/nvim

    log_success "LazyVim 配置安装完成"
}

# 配置 Lazy Extras（预装推荐插件）
# 通过 lazyvim.json 管理，与 :LazyExtras 界面中按 x 启用效果完全一致
# 安装后可随时通过 :LazyExtras 自由启用/禁用
#
# 注意：lazyvim.json 随仓库分发，正常情况下已经存在。
# 这里只作为兜底，且绝不覆盖用户已有的 extras 配置。
configure_extras() {
    local json_file="$HOME/.config/nvim/lazyvim.json"

    if [[ -f "$json_file" ]]; then
        log_info "lazyvim.json 已存在，保留现有 extras（如需调整请用 :LazyExtras）"
        return 0
    fi

    log_info "未找到 lazyvim.json，写入默认 extras..."

    cat > "$json_file" << 'EOF'
{
  "extras": [
    "lazyvim.plugins.extras.ai.claudecode",
    "lazyvim.plugins.extras.coding.mini-surround",
    "lazyvim.plugins.extras.coding.yanky",
    "lazyvim.plugins.extras.dap.core",
    "lazyvim.plugins.extras.editor.inc-rename",
    "lazyvim.plugins.extras.lang.clangd",
    "lazyvim.plugins.extras.lang.cmake",
    "lazyvim.plugins.extras.lang.go",
    "lazyvim.plugins.extras.lang.java",
    "lazyvim.plugins.extras.lang.json",
    "lazyvim.plugins.extras.lang.markdown",
    "lazyvim.plugins.extras.lang.python",
    "lazyvim.plugins.extras.lang.sql",
    "lazyvim.plugins.extras.lang.tailwind",
    "lazyvim.plugins.extras.lang.toml",
    "lazyvim.plugins.extras.lang.typescript",
    "lazyvim.plugins.extras.ui.treesitter-context"
  ],
  "install_version": 8,
  "news": {},
  "version": 8
}
EOF

    log_success "Lazy Extras 插件配置完成"
}

# OSC52 剪贴板配置
# 已随仓库分发（lua/plugins/osc52.lua），脚本不再生成，避免覆盖用户自定义版本。
# 原理：本地无 SSH 时用系统剪贴板；SSH 时由 TextYankPost 发 OSC52 序列，
#       经 tmux client tty 写入，让你本地终端设置剪贴板。
configure_clipboard() {
    if [[ -f ~/.config/nvim/lua/plugins/osc52.lua ]]; then
        log_info "OSC52 配置已随仓库提供，跳过生成"
    else
        log_warning "未找到 lua/plugins/osc52.lua —— SSH 下 yy 可能无法同步到本地剪贴板"
    fi
    return 0
}

# Markdown 远程预览配置
# 已随仓库分发（lua/plugins/markdown.lua），脚本不再生成。
# 注意：远程预览的 IP 是机器相关的，如需调整请直接改那个文件。
configure_markdown() {
    if [[ -f ~/.config/nvim/lua/plugins/markdown.lua ]]; then
        log_info "Markdown 远程预览配置已随仓库提供，跳过生成"
    else
        log_warning "未找到 lua/plugins/markdown.lua —— 远程 Markdown 预览可能不可用"
    fi
    return 0
}

# 安装插件
install_plugins() {
    log_info "正在安装插件 (这可能需要几分钟)..."

    # 等待 Lazy sync 完成后再退出
    nvim --headless \
        -c "lua require('lazy').sync({wait=true})" \
        -c "qa" 2>&1 || true

    # Mason 工具（LSP、formatter、linter）会在首次打开对应文件类型时自动安装
    log_info "Mason 工具将在首次打开对应文件类型时自动安装"

    log_success "插件安装完成"
}

# 显示安装完成信息
show_completion_info() {
    echo
    log_success "🎉 LazyVim 安装完成！"
    echo
    echo "已预装以下语言支持："
    echo "  - C/C++      clangd + CMake + DAP 调试"
    echo "  - Python     pyright + ruff + debugpy"
    echo "  - Go         gopls + goimports + gofumpt + delve"
    echo "  - Java       jdtls + java-debug-adapter"
    echo "  - TypeScript vtsls + js-debug-adapter"
    echo "  - Tailwind   tailwindcss LSP"
    echo "  - JSON       json-lsp"
    echo "  - Markdown   marksman LSP + 远程预览"
    echo
    echo "编辑器增强："
    echo "  - 编码增强 (mini-surround, yanky, inc-rename)"
    echo "  - UI 增强 (treesitter-context)"
    if [[ -n "$SSH_CLIENT" || -n "$SSH_TTY" ]]; then
        echo "  - SSH 剪贴板互通 (Neovim 内置 OSC52)"
    fi
    echo "  - Markdown 预览: nvim 中 :MarkdownPreview，浏览器访问 http://$(hostname -I 2>/dev/null | awk '{print $1}'):8888"
    echo
    echo "Extras 管理："
    echo "  - 预装的 extras 通过 lazyvim.json 管理"
    echo "  - 在 nvim 中执行 :LazyExtras 可随时启用/禁用任何 extra"
    echo
    echo "下一步操作："
    echo "1. 重启终端或重新加载终端配置"
    echo "2. 运行 'nvim' 启动 LazyVim"
    echo "3. 运行 './check-system.sh' 验证安装"
    echo
    echo "常用快捷键："
    echo "  <Space>ff  文件查找      <Space>fg  文本搜索"
    echo "  <Space>e   文件浏览器    <Space>gg  LazyGit"
    echo "  gd         跳转定义      gr         查看引用"
    echo "  <Space>cr  重命名        <Space>ca  代码操作"
    echo "  <Space>db  设置断点      <Space>dc  开始调试"
    echo
}

# 主函数
main() {
    echo "🚀 LazyVim 自动安装脚本 v3.2.0"
    echo "================================="
    echo

    # 检测操作系统
    local os=$(detect_os)
    log_info "检测到操作系统: $os"

    # 检测包管理器
    local pkg_manager=$(detect_package_manager)
    log_info "检测到包管理器: $pkg_manager"

    # 安装基础依赖
    if [[ $os == "linux" ]]; then
        install_linux_deps $pkg_manager
        install_neovim_linux
        install_tree_sitter_cli
        install_nerd_font_linux
    else
        install_macos_deps
        install_nerd_font_macos
    fi

    # 安装 LazyVim
    install_lazyvim

    # 配置开箱即用的插件
    configure_extras
    configure_clipboard
    configure_markdown

    # 安装插件
    install_plugins

    # 显示完成信息
    show_completion_info
}

# 检查运行用户
if [[ $EUID -eq 0 ]]; then
    log_info "检测到以 root 用户运行"
fi

# 运行主函数
main "$@"
