#!/bin/bash
# 机器人狗模型快速检查脚本
echo "=== 机器狗模型状态检查 ==="
echo "时间: $(date)"
echo

echo "🔍 检查进程状态..."
ps aux | grep -E "(rviz2|joint_state_publisher|robot_state_publisher)" | grep -v grep

echo
echo "🖥️  X服务器状态..."
ps aux | grep vcxsrv | grep -v grep || echo "X服务器未找到"

echo
echo "🌐 显示环境变量..."
echo "DISPLAY: $DISPLAY"

echo
echo "📊 最近ROS日志..."
ls -la /home/simon/.ros/log/$(ls -t /home/simon/.ros/log/ | head -1)/ 2>/dev/null | head -10 || echo "无ROS日志文件"

echo
echo "✅ 检查完成!"