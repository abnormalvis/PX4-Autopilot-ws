#!/bin/bash
set -e

# PX4容器入口点脚本

echo "🚀 启动PX4仿真容器..."
echo "=================================="

# 检查X11转发
if [ -n "$DISPLAY" ]; then
    echo "✅ X11显示已配置: $DISPLAY"

    # 如果没有xauth文件，创建一个默认的
    if [ ! -f /tmp/.docker.xauth ]; then
        touch /tmp/.docker.xauth
        xauth nlist $DISPLAY | sed -e 's/^..../ffff/' | xauth -f /tmp/.docker.xauth nmerge -
    fi
    export XAUTHORITY=/tmp/.docker.xauth
else
    echo "⚠️  警告: 未设置DISPLAY变量，Gazebo可能无法正常显示界面"
    export DISPLAY=:0
fi

# 设置GAZEBO模型路径
export GAZEBO_MODEL_PATH=/workspace/PX4-Autopilot/Tools/sitl_gazebo/models:${GAZEBO_MODEL_PATH}
export GAZEBO_PLUGIN_PATH=/workspace/PX4-Autopilot/Tools/sitl_gazebo/build:${GAZEBO_PLUGIN_PATH}
export GAZEBO_RESOURCE_PATH=/workspace/PX4-Autopilot/Tools/sitl_gazebo:${GAZEBO_RESOURCE_PATH}
export LD_LIBRARY_PATH=/workspace/PX4-Autopilot/Tools/sitl_gazebo/build:${LD_LIBRARY_PATH}

# 检查PX4目录
echo "📍 工作目录: $(pwd)"
if [ -d "/workspace/PX4-Autopilot" ]; then
    echo "✅ PX4源码目录存在"
else
    echo "⚠️  警告: PX4源码目录不存在，请先克隆PX4仓库"
fi

# 启动bash shell
exec "/bin/bash" "$@"