#!/bin/bash

# 系统信息和诊断脚本
# 用于检查PX4仿真环境的系统状态

set -e

echo "🔍 PX4仿真环境系统信息"
echo "========================"
echo ""

# 系统信息
echo "📊 系统信息:"
echo "  操作系统: $(lsb_release -d | cut -f2)"
echo "  内核版本: $(uname -r)"
echo "  架构: $(uname -m)"
echo "  主机名: $(hostname)"
echo ""

# 资源使用情况
echo "💻 资源使用情况:"
echo "  CPU使用率: $(top -bn1 | grep "Cpu(s)" | awk '{print $2}' | cut -d'%' -f1)"
echo "  内存总量: $(free -h | awk '/^Mem:/ {print $2}')"
echo "  空闲内存: $(free -h | awk '/^Mem:/ {print $7}')"
echo "  使用内存: $(free -h | awk '/^Mem:/ {print $3}')"
echo ""

# 磁盘空间
echo "💾 磁盘空间:"
df -h / | tail -n 1 | awk '{
    printf "  总空间: %s\n", $2
    printf "  已用: %s (%s)\n", $3, $5
    printf "  可用: %s\n", $4
}'
echo ""

# 网络信息
echo "🌐 网络信息:"
ip addr show | grep -E "^[0-9]:" | awk -F: '{print "  " $2}' | while read -r interface; do
    ip=$(ip addr show $interface | grep "inet " | awk '{print $2}' | cut -d'/' -f1)
    if [ ! -z "$ip" ]; then
        echo "  $interface: $ip"
    fi
done
echo ""

# 端口检查
echo "🔌 常用PX4端口状态:"
ports=("14556" "14557" "4560" "5760" "5762")
for port in "${ports[@]}"; do
    if netstat -tuln 2>/dev/null | grep -q ":$port "; then
        echo "  ✅ 端口 $port: 占用中"
    else
        echo "  👌 端口 $port: 可用"
    fi
done
echo ""

# 依赖检查
echo "🔧 依赖检查:"
deps=("git" "make" "cmake" "python3" "gazebo" "docker")
for dep in "${deps[@]}"; do
    if command -v $dep >/dev/null 2>&1; then
        version=$($dep --version 2>/dev/null | head -n1 | awk '{print $NF}' || echo "版本未知")
        echo "  ✅ $dep: 已安装 ($version)"
    else
        echo "  ❌ $dep: 未安装"
    fi
done
echo ""

# PX4环境检查
echo "🚁 PX4环境:"
if [ -d "${HOME}/PX4-Autopilot" ]; then
    echo "  ✅ PX4目录存在"
    if [ -f "${HOME}/PX4-Autopilot/PX4-Autopilot/Tools/sitl_gazebo/build/libgazebo_multirotor_base_plugin.so" ]; then
        echo "  ✅ Gazebo插件已构建"
    else
        echo "  ⚠️  Gazebo插件未构建"
    fi
else
    echo "  ❌ PX4目录不存在"
fi

# QGroundControl检查
if [ -f "${HOME}/QGroundControl.AppImage" ]; then
    echo "  ✅ QGroundControl已安装"
else
    echo "  ❌ QGroundControl未安装"
fi
echo ""

# Docker检查
if command -v docker >/dev/null 2>&1; then
    if docker info >/dev/null 2>&1; then
        echo "🐳 Docker状态:"
        echo "  ✅ Docker守护进程运行中"
        echo "  🔧 Docker版本: $(docker --version)"
    else
        echo "⚠️  Docker已安装但守护进程未运行"
        echo "  💡 运行: sudo systemctl start docker"
    fi
else
    echo "🐳 Docker: 未安装"
fi
echo ""

# 性能建议
echo "💡 性能建议:"
free -m | awk '/^Mem:/ {
    if ($2 < 4096) {
        print "  ⚠️  内存较少 (" $2 "MB)，建议增加内存"
    } else {
        print "  ✅ 内存充足 (" $2 "MB)"
    }
}'

if command -v nproc >/dev/null 2>&1; then
    cpu_cores=$(nproc)
    if [ $cpu_cores -lt 4 ]; then
        echo "  ⚠️  CPU核心较少 ($cpu_cores)，仿真性能可能受限"
    else
        echo "  ✅ CPU核心充足 ($cpu_cores)"
    fi
fi

# 检查温度（如果available）
if [ -f /sys/class/thermal/thermal_zone0/temp ]; then
    temp=$(cat /sys/class/thermal/thermal_zone0/temp)
    temp_c=$((temp / 1000))
    if [ $temp_c -gt 70 ]; then
        echo "  🔥 温度过高: ${temp_c}°C，注意散热"
    else
        echo "  🌡️  温度正常: ${temp_c}°C"
    fi
fi

echo ""
echo "📋 建议后续步骤:"
echo "1. 如果缺少依赖，请先安装"
echo "2. 如果PX4未初始化，运行: ./px4-sim.sh init"
echo "3. 启动仿真: ./px4-sim.sh gazebo"
echo "4. 启动地面站: ./px4-sim.sh qgc"