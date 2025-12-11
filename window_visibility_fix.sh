#!/bin/bash
# 窗口可见性修复脚本
echo "=== 机器狗GUI窗口修复工具 ==="

echo "🔍 正在检查GUI进程..."
if ps aux | grep -E "(rviz2|joint_state_publisher)" | grep -v grep > /dev/null; then
    echo "✅ ROS GUI进程正在运行"
    
    echo
    echo "🖥️  检查X服务器连接..."
    export DISPLAY=:0
    xdpyinfo | head -5 || echo "⚠️  X服务器连接检查失败"
    
    echo
    echo "📋 可用桌面窗口列表..."
    if command -v wmctrl > /dev/null 2>&1; then
        wmctrl -l | grep -E "(rviz|joint)" || echo "未找到ROS GUI窗口"
    else
        echo "wmctrl未安装，无法列出窗口"
    fi
    
    echo
    echo "🛠️  尝试激活窗口..."
    # 发送按键组合尝试激活窗口
    if command -x dotool > /dev/null 2>&1; then
        echo "使用dotool激活..."
        dotool key alt+tab
    else
        echo "使用xdotool激活..."
        xdotool key alt+tab 2>/dev/null || echo "xdotool未安装"
    fi
    
    echo
    echo "💡 提示:"
    echo "1. 检查任务栏中的ROS应用"
    echo "2. 尝试Alt+Tab切换到ROS窗口"
    echo "3. 检查屏幕边缘或最小化窗口"
    echo "4. 重启X服务器(VcXsrv)"
else
    echo "❌ ROS GUI进程未运行，需要重启模型"
    echo "使用以下命令重启:"
    echo "wsl -e bash -c 'export DISPLAY=:0 && source /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/start_model_fix.sh'"
fi