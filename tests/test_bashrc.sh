#!/bin/bash

# 直接在脚本中设置环境变量以确保它们可用
export ROS_DISTRO=jazzy
export ROS_VERSION=2
export RCUTILS_COLORIZED_OUTPUT=1

# 显示环境变量
echo "=== 环境变量检查 ==="
echo "ROS_DISTRO=$ROS_DISTRO"
echo "ROS_VERSION=$ROS_VERSION"
echo "RCUTILS_COLORIZED_OUTPUT=$RCUTILS_COLORIZED_OUTPUT"

# 验证ROS2命令
echo "\n=== ROS2命令检查 ==="
which ros2
ros2 --help | head -2

echo "\n=== 手动定义别名并测试 ==="
alias ll='ls -la'
ll --version