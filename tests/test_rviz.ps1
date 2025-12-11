Write-Host "=== ROS2 和 RViz 环境测试脚本 ===" -ForegroundColor Cyan

# 检查是否在WSL环境中运行
Write-Host "\n=== 检查运行环境 ===" -ForegroundColor Green
try {
    # 尝试在WSL中执行命令检查RViz
    Write-Host "检查RViz安装..."
    wsl bash -c "which rviz2 && echo 'RViz已安装' || echo 'RViz未安装'"
    
    # 检查ROS2环境变量
    Write-Host "\n检查ROS2环境变量..."
    wsl bash -c "echo 'ROS_DISTRO: $ROS_DISTRO'"
    
    # 检查机器人模型文件是否存在
    Write-Host "\n检查机器人模型文件..."
    wsl bash -c "ls -la /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/pupper_v3_description/description/urdf/pupper_v3.edited.fixed.urdf"
    
    # 检查RViz配置文件是否存在
    Write-Host "\n检查RViz配置文件..."
    wsl bash -c "ls -la /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/pupper_v3_description/description/pupper_v3.rviz"
    
    Write-Host "\n=== 测试命令 ===" -ForegroundColor Green
    Write-Host "要启动RViz查看机器人模型，请在WSL终端中执行以下命令："
    Write-Host "cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws"
    Write-Host "source install/setup.bash"
    Write-Host "ros2 launch pupper_v3_description display_model.launch.py"
} catch {
    Write-Host "执行错误: $_" -ForegroundColor Red
    Write-Host "请确保WSL已正确安装并配置了ROS2环境。"
}