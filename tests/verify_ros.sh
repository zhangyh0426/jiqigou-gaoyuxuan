#!/bin/bash

# 手动设置环境变量
export ROS_DISTRO=jazzy
export ROS_VERSION=2
export RCUTILS_COLORIZED_OUTPUT=1

# 手动加载ROS2设置
if [ -f /opt/ros/jazzy/setup.bash ]; then
    source /opt/ros/jazzy/setup.bash
    echo "已加载ROS2设置"
fi

# 显示环境变量
echo "=== 环境变量 ==="
echo "ROS_DISTRO=$ROS_DISTRO"
echo "ROS_VERSION=$ROS_VERSION"
echo "RCUTILS_COLORIZED_OUTPUT=$RCUTILS_COLORIZED_OUTPUT"

# 测试ROS2命令
echo "\n=== ROS2命令 ==="
which ros2
ros2 --help | head -2