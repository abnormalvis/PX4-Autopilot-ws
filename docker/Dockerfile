# PX4仿真环境Dockerfile
# 基于Ubuntu 22.04 LTS

FROM ubuntu:22.04

# 设置环境变量
ENV DEBIAN_FRONTEND=noninteractive
ENV DISPLAY=:0
ENV QT_X11_NO_MITSHM=1

# 避免tzdata等配置的交互式提示
ENV TZ=Asia/Shanghai

# 更新系统并安装基础依赖
RUN apt-get update && apt-get install -y \
    software-properties-common \
    apt-transport-https \
    ca-certificates \
    gnupg \
    lsb-release \
    && rm -rf /var/lib/apt/lists/*

# 安装PX4依赖
RUN apt-get update && apt-get install -y \
    git \
    zip \
    cmake \
    build-essential \
    ninja-build \
    pkg-config \
    python3 \
    python3-pip \
    python3-dev \
    python3-setuptools \
    python3-opencv \
    python3-matplotlib \
    python3-numpy \
    python3-scipy \
    python3-pandas \
    python3-serial \
    protobuf-compiler \
    libeigen3-dev \
    libopencv-dev \
    libgoogle-glog-dev \
    libgflags-dev \
    libprotobuf-dev \
    protobuf-compiler \
    libboost-all-dev \
    libusb-1.0-0-dev \
    libgeographic-dev \
    libjsoncpp-dev \
    && rm -rf /var/lib/apt/lists/*

# 安装Gazebo仿真器
RUN apt-get update && apt-get install -y \
    gazebo11 \
    libgazebo11-dev \
    && rm -rf /var/lib/apt/lists/*

# 安装其他仿真相关依赖
RUN apt-get update && apt-get install -y \
    libgstreamer-plugins-base1.0-dev \
    libgstreamer1.0-dev \
    gstreamer1.0-plugins-bad \
    gstreamer1.0-plugins-base \
    gstreamer1.0-plugins-good \
    gstreamer1.0-plugins-ugly \
    && rm -rf /var/lib/apt/lists/*

# 升级Python包管理器
RUN python3 -m pip install --upgrade pip

# 安装Python依赖
RUN python3 -m pip install \
    pyserial \
    px4tools \
    pymavlink \
    toml \
    jinja2 \
    rospkg \
    empy \
    lxml \
    future \
    wheel

# 创建工作目录
WORKDIR /workspace

# 设置环境变量
ENV PYTHONPATH=/workspace/PX4-Autopilot/Tools/sitl_gazebo:${PYTHONPATH}

# 复制启动脚本
COPY docker/entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

# 暴露常用端口
EXPOSE 14556/udp 14557/udp 4560/tcp 5760 5762

# 设置默认工作目录
WORKDIR /workspace/PX4-Autopilot

# 入口点
ENTRYPOINT ["/entrypoint.sh"]
CMD ["/bin/bash"]