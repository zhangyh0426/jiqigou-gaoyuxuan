#!/bin/bash

echo "=== 开始简化版环境配置 ==="

# 设置ROS2环境变量
echo "设置ROS2环境变量..."
if ! grep -q "source /opt/ros/jazzy/setup.bash" ~/.bashrc; then
    echo 'source /opt/ros/jazzy/setup.bash' >> ~/.bashrc
fi
source /opt/ros/jazzy/setup.bash

# 安装基本Python依赖
echo "安装基本Python依赖..."
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple --upgrade pip --break-system-packages
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple openai websockets pydantic pillow opencv-python --break-system-packages

# 为关键脚本添加执行权限
echo "设置脚本执行权限..."
chmod +x "$PWD/robot/start_ui.sh"
chmod +x "$PWD/robot/utils/robot.sh"
chmod +x "$PWD/robot/utils/tmux_run_robot.sh"
chmod +x "$PWD/pupper-rs/run_gui.sh"

# 创建必要目录
echo "创建必要目录..."
mkdir -p ~/.config/foxglove
mkdir -p ~/.ros/log

echo "=== 简化版环境配置完成！ ==="
echo "如果需要完整配置，可以后续手动执行setup_remaining_components.sh中的其他步骤。"