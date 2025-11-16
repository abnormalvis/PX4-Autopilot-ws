#!/bin/bash

# SSH配置脚本 - 用于香橙派PX4开发

set -e

echo "🔑 SSH配置设置脚本"
echo "===================="

# 检查SSH目录是否存在
if [ ! -d ~/.ssh ]; then
    echo "创建 ~/.ssh 目录..."
    mkdir -p ~/.ssh
    chmod 700 ~/.ssh
fi

# 生成SSH密钥（如果不存在）
if [ ! -f ~/.ssh/id_rsa ]; then
    echo "将SSH密钥添加到SSH代理中..."
    eval "$(ssh-agent -s)"
    echo "生成新的SSH密钥..."
    ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N "" -C "px4-$(hostname)-$(date +%Y%m%d)"
    echo "SSH密钥生成完成"
else
    echo "SSH密钥已存在"
fi

# 复制SSH配置模板
echo "复制SSH配置模板..."
if [ ! -f ~/.ssh/config ]; then
    cp configs/ssh-config-example ~/.ssh/config
    echo "SSH配置模板已复制到 ~/.ssh/config"
else
    echo "现有SSH配置已备份到 ~/.ssh/config.backup"
    cp ~/.ssh/config ~/.ssh/config.backup
    echo "你可以手动合并配置"
fi

# 显示公钥
echo "请将此公钥添加到香橙派的 ~/.ssh/authorized_keys 文件中："
echo "=================================================="
cat ~/.ssh/id_rsa.pub
echo "=================================================="
echo ""
echo "在香橙派上执行以下命令："
echo "1. 创建目录：mkdir -p ~/.ssh"
echo "2. 创建文件：touch ~/.ssh/authorized_keys"
echo "3. 添加权限：chmod 700 ~/.ssh && chmod 600 ~/.ssh/authorized_keys"
echo "4. 添加上面的公钥到 ~/.ssh/authorized_keys 文件"
echo ""
echo "然后你可以通过以下命令连接到香橙派："
echo "ssh orangepi-px4"
echo ""
echo "如果你需要修改香橙派的IP地址或其他配置，请编辑 ~/.ssh/config 文件"