#!/usr/bin/env bash
set -o pipefail 2>/dev/null || true

RED='\033[1;31m'
GREEN='\033[1;32m'
YELLOW='\033[1;33m'
BLUE='\033[1;34m'
PURPLE='\033[1;35m'
CYAN='\033[1;36m'
NC='\033[0m'
BOLD='\033[1m'
UNDERLINE='\033[4m'
DIM='\033[2m'

ICON_OK="✓"
ICON_ERR="✗"
ICON_WARN="⚠"
ICON_ARROW="▶"

info()    { printf "${CYAN}%s${NC}\n" "$*"; }
success() { printf "${GREEN}%s %s${NC}\n" "$ICON_OK" "$*"; }
warn()    { printf "${YELLOW}%s %s${NC}\n" "$ICON_WARN" "$*"; }
error()   { printf "${RED}%s %s${NC}\n" "$ICON_ERR" "$*"; }

divider() {
    printf "${DIM}────────────────────────────────────────────────────${NC}\n"
}

show_step() {
    local cur=$1 total=$2 title=$3
    local filled=$(( cur * 20 / total ))
    local empty=$(( 20 - filled ))
    local bar=""
    for ((i=0; i<filled; i++)); do bar+="█"; done
    for ((i=0; i<empty; i++)); do bar+="░"; done

    printf "\n${PURPLE}${ICON_ARROW} ${BOLD}${UNDERLINE}步骤 %d/%d${NC} ${DIM}[%s]${NC}\n" \
        "$cur" "$total" "$bar"
    printf "${CYAN}  %s${NC}\n" "$title"
    divider
}

check_file() {
    if [ ! -f "$1" ]; then
        error "文件 $1 不存在！"
        exit 1
    fi
}

check_extract_path() {
    if [ ! -d "$1" ]; then
        error "解压路径 $1 不存在！"
        exit 1
    fi
}

human_size() {
    local bytes=${1:-0}
    case "$bytes" in
        ''|*[!0-9]*) bytes=0 ;;
    esac
    if [ "$bytes" -ge 1073741824 ]; then
        printf "%d.%02d GB" \
            $(( bytes / 1073741824 )) \
            $(( (bytes % 1073741824) * 100 / 1073741824 ))
    elif [ "$bytes" -ge 1048576 ]; then
        printf "%d.%02d MB" \
            $(( bytes / 1048576 )) \
            $(( (bytes % 1048576) * 100 / 1048576 ))
    elif [ "$bytes" -ge 1024 ]; then
        printf "%d.%01d KB" \
            $(( bytes / 1024 )) \
            $(( (bytes % 1024) * 10 / 1024 ))
    else
        printf "%d B" "$bytes"
    fi
}

draw_bar() {
    local pct=$1
    local extra=$2
    local width=15
    local filled=$(( pct * width / 100 ))
    local empty=$(( width - filled ))
    local bar=""
    for ((i=0; i<filled; i++)); do bar+="█"; done
    for ((i=0; i<empty; i++)); do bar+="░"; done
    printf "\r\033[K${CYAN}[%s]${NC} ${BOLD}%3d%%${NC} %s" "$bar" "$pct" "$extra"
}

extract_with_progress() {
    local src=$1
    local dest=$2
    local name=$3

    check_file "$src"
    check_extract_path "$dest"

    local total_size
    total_size=$(stat -c%s "$src" 2>/dev/null || echo 0)
    local start_time
    start_time=$(date +%s)

    printf "\n"
    printf "${YELLOW}  正在解压 ${BOLD}%s${NC}${YELLOW} ...${NC}\n" "$name"
    printf "${DIM}  源: %s (%s)  目标: %s${NC}\n" "$src" "$(human_size "$total_size")" "$dest"
    printf "\n"

    local base_size
    base_size=$(du -sb "$dest" 2>/dev/null)
    base_size=${base_size%%[[:space:]]*}
    case "$base_size" in
        ''|*[!0-9]*) base_size=0 ;;
    esac

    tar -C "$dest" -xJf "$src" >/dev/null 2>&1 &
    local tar_pid=$!

    local pct=0
    local last_pct=-1
    while kill -0 "$tar_pid" 2>/dev/null; do
        local now_size
        now_size=$(du -sb "$dest" 2>/dev/null)
        now_size=${now_size%%[[:space:]]*}
        case "$now_size" in
            ''|*[!0-9]*) now_size=0 ;;
        esac
        local delta=$(( now_size - base_size ))
        [ "$delta" -lt 0 ] && delta=0
        if [ "$total_size" -gt 0 ]; then
            pct=$(( delta * 100 / total_size ))
            [ "$pct" -gt 99 ] && pct=99
        fi
        local elapsed=$(( $(date +%s) - start_time ))
        if [ "$pct" != "$last_pct" ]; then
            draw_bar "$pct" "$(printf '%s/%s %ds' \
                "$(human_size "$delta")" "$(human_size "$total_size")" "$elapsed")"
            last_pct=$pct
        fi
        sleep 0.3
    done

    wait "$tar_pid"
    local rc=$?

    if [ $rc -eq 0 ]; then
        local elapsed=$(( $(date +%s) - start_time ))
        draw_bar 100 "$(printf '完成 %ds' "$elapsed")"
        printf "\n"
        success "解压成功：$name"
    else
        printf "\n"
        error "解压失败：$name（请检查文件是否损坏或路径是否正确）"
        exit 1
    fi
}

show_banner() {
    printf '\033[2J\033[H'
    printf "\033[38;5;27m███████╗ ██████╗ ██╗  ██╗ ██████╗ ███████╗       ██╗   ██╗██████╗ \n"
    printf "\033[38;5;27m██╔════╝██╔═══██╗╚██╗██╔╝██╔═══██╗██╔════╝       ██║   ██║╚════██╗\n"
    printf "\033[38;5;27m█████╗  ██║   ██║ ╚███╔╝ ██║   ██║███████╗█████╗ ██║   ██║ █████╔╝\n"
    printf "\033[38;5;45m██╔══╝  ██║   ██║ ██╔██╗ ██║   ██║╚════██║╚════╝ ╚██╗ ██╔╝ ╚═══██╗\n"
    printf "\033[38;5;45m██║     ╚██████╔╝██╔╝ ██╗╚██████╔╝███████║       ╚████╔╝ ██████╔╝\n"
    printf "\033[38;5;45m╚═╝      ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ╚══════╝        ╚═══╝  ╚═════╝ \033[0m\n"
    printf "${YELLOW}═════════════════ FOX-OS-v2 系统 ═════════════════${NC}\n"
    printf "${CYAN}本仿真器由 b站狐尼克的梦 构建，在此感谢所有对我有所帮助的人${NC}\n"
    printf "${YELLOW}Afei, Asai, waim908, Deemo, 小白一枚, 莫泽, 咔咔龙, hostei 等大佬帮助${NC}\n"
    printf "${GREEN}感谢 mobox 开发人员，感谢所有对模拟器付出的人${NC}\n\n"
}

total_steps=7
current_step=1
show_banner

show_step $current_step $total_steps "请选择你的处理器类型"
printf "  ${GREEN}1${NC}) 高通骁龙\n"
printf "  ${GREEN}2${NC}) 天玑或其它\n\n"
printf "${DIM}  提示：若 10 秒内无输入，将默认选择【2. 天玑或其它】${NC}\n"
read -r -t 10 -p "  请输入选项 (1 或 2): " processor_choice

if [ -z "$processor_choice" ]; then
    processor_choice="2"
    printf "\n"
    warn "超时未选择，已自动选择: 2) 天玑或其它"
elif [ "$processor_choice" != "1" ] && [ "$processor_choice" != "2" ]; then
    processor_choice="2"
    printf "\n"
    warn "无效输入，自动使用默认选项: 2) 天玑或其它"
fi

if [ "$processor_choice" == "1" ]; then
    success "当前选择: 高通骁龙"
else
    success "当前选择: 天玑或其它"
fi
sleep 1
((current_step++))

show_step $current_step $total_steps "恢复完整备份"
extract_with_progress "/sdcard/termux.tar.xz" "/data/data/com.termux/files" "Termux 完整备份"
((current_step++))

show_step $current_step $total_steps "安装 Kali 环境"
extract_with_progress "/sdcard/kali.tar.xz" "/data/data/com.termux/files" "Kali 容器"
((current_step++))

show_step $current_step $total_steps "安装 glibc 核心组件"
extract_with_progress "/sdcard/glibc.tar.xz" "/data/data/com.termux/files" "glibc 核心组件"
((current_step++))

show_step $current_step $total_steps "系统权限配置"
info "  正在设置安全权限..."
chmod a+x "$PREFIX/bin/startonwine" "$PREFIX/bin/stopwine" \
          "$PREFIX/bin/wine_menu.py" "$PREFIX/bin/app.py"
success "权限配置完成"
((current_step++))

show_step $current_step $total_steps "系统自动修复"
printf "${BOLD}  按回车开始系统修复（10 秒后自动继续）...${NC}\n"
read -r -t 10

printf "\n${YELLOW}  修复 Kali 用户配置...${NC}\n"
if pd login kali --shared-tmp -- /bin/bash -c 'apt-get update && apt-get reinstall sudo -y'; then
    success "sudo 安装成功"
    pd login kali --shared-tmp -- /bin/bash -c \
        'echo "user ALL=(ALL:ALL) ALL" >> /etc/sudoers'
    success "sudo 配置完成"
else
    error "sudo 安装失败"
fi

pd login kali --shared-tmp -- /bin/bash -c 'dpkg --configure -a'
success "Kali 包修复完成"

if [ "$processor_choice" == "2" ]; then
    printf "\n${YELLOW}  检测到天玑或其它处理器，正在调整环境变量配置...${NC}\n"
    pd login kali --shared-tmp -- /bin/bash -c '
        PROFILE_PATH="/home/fox/.profile"
        if [ -f "$PROFILE_PATH" ]; then
            cp "$PROFILE_PATH" "${PROFILE_PATH}.bak"
            sed -i "s/^export/#export/" "$PROFILE_PATH"
            echo -e "\033[1;32m✓ 已注释 $PROFILE_PATH 中的 export 行\033[0m"
            echo -e "\033[1;33m  备份文件保存为: ${PROFILE_PATH}.bak\033[0m"
        else
            echo -e "\033[1;31m✗ 警告: $PROFILE_PATH 不存在，跳过修改\033[0m"
        fi
    '
    success "针对天玑/其它处理器的环境优化已完成"
else
    printf "\n"
    success "检测到高通骁龙处理器，保持原环境配置不变"
fi

success "系统修复完成"
((current_step++))

show_step $current_step $total_steps "安装完成"
printf "\033[38;5;27m███████╗ ██████╗ ██╗  ██╗ ██████╗ ███████╗       ██╗   ██╗██████╗ \n"
printf "\033[38;5;27m██╔════╝██╔═══██╗╚██╗██╔╝██╔═══██╗██╔════╝       ██║   ██║╚════██╗\n"
printf "\033[38;5;27m█████╗  ██║   ██║ ╚███╔╝ ██║   ██║███████╗█████╗ ██║   ██║ █████╔╝\n"
printf "\033[38;5;45m██╔══╝  ██║   ██║ ██╔██╗ ██║   ██║╚════██║╚════╝ ╚██╗ ██╔╝ ╚═══██╗\n"
printf "\033[38;5;45m██║     ╚██████╔╝██╔╝ ██╗╚██████╔╝███████║       ╚████╔╝ ██████╔╝\n"
printf "\033[38;5;45m╚═╝      ╚═════╝ ╚═╝  ╚═╝ ╚═════╝ ╚══════╝        ╚═══╝  ╚═════╝ \033[0m\n"
divider
printf "${BOLD}  使用说明：${NC}\n"
printf "  ${YELLOW}▶ 启动命令: ${GREEN}Foxos${NC}\n"
printf "  ${YELLOW}▶ 文件管理: 桌面双击 ${GREEN}Wine菜单${NC}\n"
printf "  ${YELLOW}▶ 技术支持: ${CYAN}https://fox-os.com${NC}\n"
printf "  ${YELLOW}▶ 问题反馈: ${CYAN}QQ：837746893${NC}\n"
divider
printf "\n${RED}  请杀后台后重新进入系统以应用所有更改！${NC}\n"
printf "\n${GREEN}  安装已完成！感谢您使用 FOX-OS-v2 系统！${NC}\n"
exit 0