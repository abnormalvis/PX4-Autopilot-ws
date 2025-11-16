# PX4飞控仿真仓库

这个仓库用于在香橙派(Orange Pi)上运行PX4飞控仿真，支持通过SSH远程开发。

## 系统要求

- Ubuntu 22.04 LTS
- Docker
- SSH访问
- 至少4GB内存
- 32GB+存储空间

## 快速开始

### 1. 环境配置

```bash
# 安装基本依赖
sudo apt update
sudo apt install -y git curl wget

# 克隆本仓库
git clone https://github.com/abnormalvis/PX4-Autopilot-ws.git
cd PX4-Autopilot-ws
```

### 2. PX4仿真设置

运行初始化脚本：
```bash
./scripts/init-px4-simulation.sh
```

### 3. 启动仿真

```bash
make px4_sitl gazebo
```

## SSH远程开发

香橙派IP地址配置在 `.ssh/config` 文件中。

```bash
# 从主机连接到香橙派
ssh orangepi-px4
```

## 文件结构

```
PX4-Autopilot-ws/
├── README.md              # 这个文件
├── scripts/               # 初始化和管理脚本
├── configs/               # 配置文件
├── docker/               # Docker相关文件
├── docs/                 # 文档
└── tools/                # 开发工具
```

## 注意事项

- 确保香橙派有足够的散热
- 监控CPU和内存使用情况
- 定期备份重要配置