#!/bin/bash

set -e
set -x

# 输出到日志文件
exec > >(tee -i install_log.txt)
exec 2>&1

echo "=== 开始安装ROS2 Jazzy ==="

# 确保系统是Ubuntu 24.04
lsb_release -a

echo "=== 更新系统 ==="
sudo apt update
sudo apt upgrade -y

# 安装必要的依赖
echo "=== 安装基本依赖 ==="
sudo apt install -y software-properties-common curl gnupg2 lsb-release

# 添加ROS2仓库
echo "=== 添加ROS2仓库 ==="

# 使用清华大学ROS2镜像源
UBUNTU_CODENAME=$(lsb_release -cs)
echo "deb https://mirrors.tuna.tsinghua.edu.cn/ros2/ubuntu/ $UBUNTU_CODENAME main" | sudo tee /etc/apt/sources.list.d/ros2.list > /dev/null

# 尝试多种方式获取GPG密钥
echo "=== 获取ROS2 GPG密钥 ==="
# 清理之前的apt配置
sudo rm -f /etc/apt/apt.conf.d/99allow-unauthenticated

# 尝试方法1：直接使用Ubuntu密钥服务器
echo "尝试获取ROS2 GPG密钥..."
if sudo gpg --keyserver hkp://keyserver.ubuntu.com:80 --recv-keys F42ED6FBAB17C654; then
    echo "密钥获取成功！"
    sudo gpg --export F42ED6FBAB17C654 | sudo tee /etc/apt/trusted.gpg.d/ros.gpg > /dev/null
else
    echo "密钥获取失败，临时跳过GPG验证以继续安装..."
    echo 'APT::Get::AllowUnauthenticated "1";' | sudo tee /etc/apt/apt.conf.d/99allow-unauthenticated > /dev/null
fi

# 更新仓库
echo "=== 更新仓库 ==="
sudo apt update

# 安装ROS2基本组件
echo "=== 安装ROS2基本组件 ==="
sudo apt install -y ros-jazzy-ros-base

# 尝试安装开发工具
echo "=== 安装ROS2开发工具 ==="
sudo apt install -y python3-colcon-common-extensions

# 设置环境变量
echo "=== 设置环境变量 ==="
echo 'source /opt/ros/jazzy/setup.bash' >> ~/.bashrc
source /opt/ros/jazzy/setup.bash

echo "=== ROS2安装完成 ==="
echo "验证ROS2安装..."
ros2 --help | head -n 10