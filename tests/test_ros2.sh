#!/bin/bash

echo "=== ROS2 环境测试脚本 ==="
echo "注意：在ROS2 Jazzy版本中，'ros2 version'命令不存在，这是正常的"

echo -e "\n=== 检查ROS2安装 ==="
which ros2

# 直接source ROS2设置
echo -e "\n=== 加载ROS2环境 ==="
source /opt/ros/jazzy/setup.bash

# 测试ROS2基本功能
echo -e "\n=== 测试ROS2命令功能 ==="
echo "1. 查看可用的ROS2命令:"
ros2 --help | head -15

echo -e "\n2. 列出话题 (如果有运行中的节点):"
ros2 topic list

echo -e "\n3. 查看ROS2包信息:"
ros2 pkg list | head -10

echo -e "\n=== 关于版本信息 ==="
echo "在ROS2中，可以通过以下方式获取版本信息:"
echo "1. 检查ROS_DISTRO环境变量: $ROS_DISTRO"
echo "2. 查看ROS2安装路径: /opt/ros/jazzy/"
echo "3. 使用pkg命令查看特定包的版本: ros2 pkg xml rclcpp | grep version"

echo -e "\n=== 结论 ==="
echo "如果以上命令都能正常执行，说明ROS2环境配置正确。"
echo "'ros2 --version'命令在ROS2 Jazzy版本中不存在，请使用上述方法查看版本信息。"