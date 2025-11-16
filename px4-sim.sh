#!/bin/bash

# PX4仿真管理脚本
# 用法：./px4-sim.sh [command] [options]

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PX4_DIR="${HOME}/PX4-Autopilot/PX4-Autopilot"

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 显示帮助信息
show_help() {
    echo -e "${BLUE}PX4仿真管理脚本${NC}"
    echo "===================="
    echo "用法: $0 [COMMAND] [OPTIONS]"
    echo ""
    echo "命令:"
    echo "  init        初始化PX4环境"
    echo "  build       构建PX4固件"
    echo "  sim         启动PX4仿真 (使用make命令)"
    echo "  gazebo      启动Gazebo仿真"
    echo "  jmavsim     启动JMavSim仿真"
    echo "  docker      使用Docker启动仿真"
    echo "  qgc         启动QGroundControl"
    echo "  clean       清理构建文件"
    echo "  status      显示状态信息"
    echo "  help        显示此帮助信息"
    echo ""
    echo "选项:"
    echo "  -v, --verbose   详细输出"
    echo "  -q, --quiet     安静模式"
    echo ""
    echo "示例:"
    echo "  $0 init                  # 初始化PX4环境"
    echo "  $0 gazebo                # 启动Gazebo仿真"
    echo "  $0 docker build          # 构建Docker镜像"
    echo "  $0 docker up             # 启动Docker容器"
    echo ""
}

# 打印消息
log_info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# 检查依赖
check_dependencies() {
    local missing_deps=()

    # 检查必需的工具
    for tool in git make cmake python3; do
        if ! command -v $tool >/dev/null 2>&1; then
            missing_deps+=($tool)
        fi
    done

    if [ ${#missing_deps[@]} -ne 0 ]; then
        log_error "缺少依赖: ${missing_deps[*]}"
        log_info "运行以下命令安装依赖:"
        echo "sudo apt update && sudo apt install -y ${missing_deps[*]}"
        exit 1
    fi
}

# 初始化PX4环境
init_px4() {
    log_info "初始化PX4环境..."

    # 检查并克隆PX4仓库
    if [ ! -d "$PX4_DIR" ]; then
        log_info "正在克隆PX4仓库..."
        mkdir -p "${HOME}/PX4-Autopilot"
        cd "${HOME}/PX4-Autopilot"
        git clone https://github.com/PX4/PX4-Autopilot.git --recursive
    fi

    # 运行初始化脚本
    if [ -f "$SCRIPT_DIR/scripts/init-px4-simulation.sh" ]; then
        log_info "运行PX4初始化脚本..."
        bash "$SCRIPT_DIR/scripts/init-px4-simulation.sh"
    else
        log_warn "初始化脚本不存在: $SCRIPT_DIR/scripts/init-px4-simulation.sh"
    fi

    log_info "PX4环境初始化完成！"
}

# 构建PX4固件
build_px4() {
    log_info "构建PX4固件..."

    if [ ! -d "$PX4_DIR" ]; then
        log_error "PX4目录不存在: $PX4_DIR"
        log_info "请先运行: $0 init"
        exit 1
    fi

    cd "$PX4_DIR"

    # 清理旧的构建
    log_info "清理旧的构建文件..."
    make clean >/dev/null 2>&1 || true

    # 构建仿真固件
    log_info "构建PX4仿真固件..."
    make px4_sitl_default

    log_info "PX4固件构建完成！"
}

# 启动Gazebo仿真
start_gazebo() {
    log_info "启动Gazebo仿真..."

    if [ ! -d "$PX4_DIR" ]; then
        log_error "PX4目录不存在: $PX4_DIR"
        exit 1
    fi

    cd "$PX4_DIR"

    # 设置环境变量
    export PX4_SIM_MODEL=iris
    export PX4_SIM_WORLD=empty

    log_info "使用模型: $PX4_SIM_MODEL"
    log_info "使用世界: $PX4_SIM_WORLD"

    make px4_sitl gazebo
}

# 启动JMavSim仿真
start_jmavsim() {
    log_info "启动JMavSim仿真..."

    if [ ! -d "$PX4_DIR" ]; then
        log_error "PX4目录不存在: $PX4_DIR"
        exit 1
    fi

    cd "$PX4_DIR"

    make px4_sitl jmavsim
}

# Docker相关操作
docker_ops() {
    local docker_cmd=$1

    case $docker_cmd in
        build)
            log_info "构建Docker镜像..."
            cd "$SCRIPT_DIR/docker"
            docker build -t px4-simulation .
            ;;
        up)
            log_info "启动Docker容器..."
            cd "$SCRIPT_DIR/docker"
            docker-compose up -d
            log_info "容器已启动，可以使用: docker-compose exec px4-simulation bash"
            ;;
        down)
            log_info "停止Docker容器..."
            cd "$SCRIPT_DIR/docker"
            docker-compose down
            ;;
        shell)
            log_info "进入Docker容器..."
            cd "$SCRIPT_DIR/docker"
            docker-compose exec px4-simulation bash
            ;;
        qgc)
            log_info "启动带QGroundControl的Docker容器..."
            cd "$SCRIPT_DIR/docker"
            docker-compose --profile with-qgc up -d
            ;;
        *)
            log_error "未知的Docker命令: $docker_cmd"
            echo "支持的Docker命令: build, up, down, shell, qgc"
            exit 1
            ;;
    esac
}

# 启动QGroundControl
start_qgc() {
    log_info "启动QGroundControl..."

    if [ -f "${HOME}/QGroundControl.AppImage" ]; then
        cd ~
        ./QGroundControl.AppImage &
        log_info "QGroundControl已启动！"
    else
        log_error "QGroundControl AppImage不存在"
        log_info "请先运行初始化脚本安装QGroundControl"
        exit 1
    fi
}

# 清理构建文件
clean_build() {
    log_info "清理构建文件..."

    if [ -d "$PX4_DIR" ]; then
        cd "$PX4_DIR"
        make clean
        rm -rf build/
        log_info "构建文件已清理！"
    else
        log_warn "PX4目录不存在，无需清理"
    fi
}

# 显示状态信息
show_status() {
    log_info "PX4仿真环境状态"
    echo "==================="
    echo "PX4目录: $PX4_DIR"

    if [ -d "$PX4_DIR" ]; then
        log_info "✅ PX4目录存在"
        if [ -f "$PX4_dir/Tools/sitl_gazebo/build/libgazebo_multirotor_base_plugin.so" ]; then
            log_info "✅ Gazebo插件已构建"
        else
            log_warn "⚠️  Gazebo插件未构建"
        fi
    else
        log_info "❌ PX4目录不存在"
    fi

    # 检查Docker
    if command -v docker >/dev/null 2>&1; then
        if docker info >/dev/null 2>&1; then
            log_info "✅ Docker已安装并运行"
        else
            log_warn "⚠️  Docker已安装但未运行"
        fi
    else
        log_warn "⚠️  Docker未安装"
    fi

    # 检查QGroundControl
    if [ -f "${HOME}/QGroundControl.AppImage" ]; then
        log_info "✅ QGroundControl已安装"
    else
        log_info "❌ QGroundControl未安装"
    fi

    # PX4环境变量
    echo "环境变量:"
    echo "  PX4_ROOT: ${PX4_ROOT:-"未设置"}"
    echo "  GAZEBO_MODEL_PATH: ${GAZEBO_MODEL_PATH:-"未设置"}"

    # 端口状态
    echo ""
    log_info "常用端口状态:"

    local ports=("14556" "14557" "4560" "5760" "5762")
    for port in "${ports[@]}"; do
        if netstat -tuln 2>/dev/null | grep -q ":$port "; then
            log_info "✅ 端口 $port 已被占用"
        else
            log_info "✅ 端口 $port 可用"
        fi
    done
}

# 主函数
main() {
    # 默认命令
    local cmd="help"

    if [ $# -gt 0 ]; then
        cmd=$1
        shift
    fi

    case $cmd in
        init)
            check_dependencies
            init_px4
            ;;
        build)
            build_px4
            ;;
        gazebo)
            start_gazebo
            ;;
        jmavsim)
            start_jmavsim
            ;;
        qgc)
            start_qgc
            ;;
        docker)
            docker_ops "$1"
            ;;
        clean)
            clean_build
            ;;
        status)
            show_status
            ;;
        help|--help|-h)
            show_help
            ;;
        *)
            log_error "未知命令: $cmd"
            show_help
            exit 1
            ;;
    esac
}

# 如果直接运行脚本
if [[ "${BASH_SOURCE[0]}" == "${0}" ]]; then
    main "$@"
fi