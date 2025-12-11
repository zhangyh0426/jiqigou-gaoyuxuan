#!/bin/bash

# 重新加载.bashrc
source ~/.bashrc

# 显示环境变量
echo "=== 环境变量检查 ==="
echo "ROS_DISTRO=$ROS_DISTRO"
echo "ROS_VERSION=$ROS_VERSION"
echo "RCUTILS_COLORIZED_OUTPUT=$RCUTILS_COLORIZED_OUTPUT"

# 验证ROS2命令
echo "\n=== ROS2命令检查 ==="
which ros2
ros2 --help | head -2