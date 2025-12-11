#!/bin/bash

# 机器狗模型显示修复脚本
echo "=== 机器狗模型显示修复 ==="

# 1. 设置环境变量
export DISPLAY=:0
export LIBGL_ALWAYS_INDIRECT=0
export QT_X11_NO_MITSHM=1

echo "✓ 环境变量已设置"
echo "  DISPLAY=$DISPLAY"
echo "  LIBGL_ALWAYS_INDIRECT=$LIBGL_ALWAYS_INDIRECT"

# 2. 清理之前的进程
echo "清理之前的进程..."
pkill -f "ros2.*study_dog" 2>/dev/null
pkill -f "rviz2" 2>/dev/null
pkill -f "robot_state_publisher" 2>/dev/null
pkill -f "joint_state_publisher" 2>/dev/null

sleep 2

# 3. 进入工作空间
cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws

# 4. 启动模型显示
echo "启动机器狗模型显示..."
source install/setup.bash

# 设置ROS 2相关环境变量
export ROS_DOMAIN_ID=0
export RMW_IMPLEMENTATION=rmw_fastrtps_cpp

# 启动显示
ros2 launch study_dog_description display_model.launch.py

echo "=== 启动完成 ==="