#!/bin/bash
# 机器狗站立行走控制启动脚本
# Pupper Stand and Walk Control Launch Script

echo "==================================="
echo "机器狗站立行走控制系统启动"
echo "Pupper Stand-Walk Control System Startup"
echo "==================================="

# 检查ROS2环境 (Check ROS2 Environment)
if [ -z "$ROS_DISTRO" ]; then
    echo "错误：ROS2环境未设置 (Error: ROS2 Environment Not Set)"
    echo "请先source ROS2环境 (Please source ROS2 environment first)"
    exit 1
fi

echo "ROS2版本: $ROS_DISTRO"

# 启动控制器管理器 (Start Controller Manager)
echo "启动控制器管理器... (Starting Controller Manager...)"
ros2 run controller_manager spawner forward_position_controller &
ros2 run controller_manager spawner forward_kp_controller &
ros2 run controller_manager spawner forward_kd_controller &

sleep 3

# 启动简单站立行走控制器 (Start Simple Stand-Walk Controller)
echo "启动简单站立行走控制器... (Starting Simple Stand-Walk Controller...)"
python3 simple_stand_walk.py &
CONTROLLER_PID=$!

sleep 2

# 启动命令发布器 (Start Command Publisher)
echo "启动命令发布器... (Starting Command Publisher...)"
echo "您可以在新终端中运行: python3 pupper_command_publisher.py"
echo "(You can run in a new terminal: python3 pupper_command_publisher.py)"

echo ""
echo "==================================="
echo "系统启动完成！ (System Startup Complete!)"
echo "可用命令: (Available Commands):"
echo "  stand - 站立 (Stand Up)"
echo "  sit   - 坐下 (Sit Down)" 
echo "  walk  - 行走 (Start Walking)"
echo "  stop  - 停止 (Stop Walking)"
echo "==================================="

# 等待控制器进程 (Wait for Controller Process)
wait $CONTROLLER_PID

echo "控制器已停止 (Controller Stopped)"