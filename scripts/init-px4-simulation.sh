#!/bin/bash

# PX4飞控仿真环境初始化脚本
# 适用于Ubuntu 22.04 和香橙派

set -e

echo "🔧 开始初始化PX4飞控仿真环境..."

# 颜色输出
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查是否为root用户
if [ "$EUID" -ne 0 ]; then
   echo -e"${YELLOW}注意：某些操作可能需要sudo权限${NC}"
fi

# 更新系统
echo -e "${GREEN}📦 更新系统包...${NC}"
sudo apt update -y
sudo apt upgrade -y

# 安装基本依赖
echo -e "${GREEN}📦 安装基本依赖...${NC}"
sudo apt install -y \
    git \
    curl \
    wget \
    build-essential \
    cmake \
    ninja-build \
    pkg-config \
    python3-pip \
    python3-dev \
    python3-opencv \
    python3-matplotlib \
    python3-numpy \
    python3-scipy \
    python3-pandas \
    software-properties-common

# 升级pip
echo -e "${GREEN}🔄 升级Python pip...${NC}"
pip3 install --upgrade pip

# 安装PX4 Python依赖
echo -e "${GREEN}📦 安装PX4 Python依赖...${NC}"
pip3 install --user pyserial px4tools pymavlink toml jinja2

# 安装Gazebo
echo -e "${GREEN}📦 安装Gazebo仿真器...${NC}"
sudo apt install -y \
    gazebo \
    libgazebo-dev \
    gazebo9-plugin-base \
    ros-gazebo-ros-pkgs \
    ros-gazebo-plugins || true

# 安装其他仿真相关依赖
echo -e "${GREEN}📦 安装仿真依赖...${NC}"
sudo apt install -y \
    protobuf-compiler \
    libeigen3-dev \
    libopencv-dev \
    libgoogle-glog-dev \
    libgflags-dev \
    libprotobuf-dev \
    protobuf-compiler \
    libboost-all-dev \
    libusb-1.0-0-dev \
    libgeographic-dev

# 创建PX4工作目录
echo -e "${GREEN}📁 创建PX4工作目录...${NC}"
mkdir -p ~/PX4-Autopilot
cd ~/PX4-Autopilot

# 克隆PX4官方仓库
echo -e "${GREEN}📥 克隆PX4-AUTOPILOT仓库...${NC}"
if [ ! -d "PX4-Autopilot" ]; then
    git clone https://github.com/PX4/PX4-Autopilot.git --recursive
fi

cd PX4-Autopilot

# 运行PX4环境脚本
echo -e "${GREEN}⚙️  运行PX4环境配置...${NC}"
bash ./Tools/setup/ubuntu.sh

# 安装缺少的依赖
echo -e "${GREEN}📦 安装额外的依赖...${NC}"
sudo apt install -y \
    libgstreamer-plugins-base1.0-dev \
    libgstreamer1.0-dev \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-ugly \
    libjsoncpp-dev

# 配置环境变量
echo -e "${GREEN}⚙️  配置环境变量...${NC}"
cat >> ~/.bashrc << 'EOF'

# PX4环境变量
export PX4_ROOT=~/PX4-Autopilot/PX4-Autopilot
export GAZEBO_MODEL_PATH=$PX4_ROOT/Tools/sitl_gazebo/models:$GAZEBO_MODEL_PATH
export GAZEBO_PLUGIN_PATH=$PX4_root/Tools/sitl_gazebo/build:$GAZEBO_PLUGIN_PATH
export GAZEBO_RESOURCE_PATH=$PX4_ROOT/Tools/sitl_gazebo:$GAZEBO_RESOURCE_PATH
export LD_LIBRARY_PATH=$PX4_ROOT/Tools/sitl_gazebo/build:$LD_LIBRARY_PATH
EOF

# 安装QGroundControl
echo -e "${GREEN}📥 安装QGroundControl地面站...${NC}"
cd ~
wget https://d176tv9ibo4jno.cloudfront.net/latest/QGroundControl.AppImage
chmod +x QGroundControl.AppImage
sudo apt install -y fuse

# 创建桌面快捷方式
echo -e "${GREEN}🖥️  创建QGroundControl快捷方式...${NC}"
cat > ~/Desktop/QGroundControl.desktop << 'EOF'
[Desktop Entry]
Version=1.0
Type=Application
Name=QGroundControl
Comment=Open source ground control app for drones
Exec=/home/$USER/QGroundControl.AppImage
Icon=qgroundcontrol
Terminal=false
Categories=Utility;
EOF

chmod +x ~/Desktop/QGroundControl.desktop

# 创建SSH配置模板
echo -e "${GREEN}🔑 创建SSH配置模板...${NC}"
mkdir -p ~/.ssh
cat > ~/.ssh/config << 'EOF'
# 香橙派PX4开发配置
Host orangepi-px4
    HostName 192.168.1.100  # 替换为你的香橙派IP地址
    Port 22
    User orangepi            # 替换为你的香橙派用户名
    IdentityFile ~/.ssh/id_rsa
    ForwardAgent yes
    ForwardX11 yes
EOF

echo -e "${GREEN}✅ PX4飞控仿真环境初始化完成！${NC}"
echo ""
echo -e "${YELLOW}💡 后续步骤：${NC}"
echo "1. 修改 ~/.ssh/config 中的香橙派IP地址和用户名"
echo "2. 配置SSH密钥：ssh-copy-id orangepi-px4"
echo "3. 重启终端或执行：source ~/.bashrc"
echo "4. 测试PX4仿真：cd ~/PX4-Autopilot/PX4-Autopilot && make px4_sitl gazebo"
echo "5. 启动QGroundControl地面站：./QGroundControl.AppImage"
echo ""
echo -e "${GREEN}🔗 相关命令：${NC}"
echo "  启动仿真: make px4_sitl gazebo"
echo "  启动JMavSim: make px4_sitl jmavsim"
echo "  构建固件: make px4_fmu-v5_default"
echo "  清理构建: make clean"