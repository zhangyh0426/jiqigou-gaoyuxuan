#!/bin/bash

set -e
set -x

echo "=== 开始全面环境配置 ==="

# 获取脚本所在目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# 确保ROS2环境变量已设置
if ! grep -q "source /opt/ros/jazzy/setup.bash" ~/.bashrc; then
    echo 'source /opt/ros/jazzy/setup.bash' >> ~/.bashrc
fi
source /opt/ros/jazzy/setup.bash

# 安装必要的系统开发库
echo "=== 安装系统开发库 ==="
sudo apt install -y python3-pip libglfw3-dev portaudio19-dev libasound-dev libportaudio2

# 安装Python包（使用清华大学PyPI镜像）
echo "=== 安装Python依赖包 ==="
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple wandb glfw openai[realtime] pyaudio pydub numpy sounddevice matplotlib pandas jax jaxlib mujoco brax flax --break-system-packages

# 安装ROS2特定包
echo "=== 安装ROS2特定包 ==="
sudo apt install -y python3-colcon-common-extensions python3-rosdep

# 配置rosdep使用国内源
echo "=== 配置rosdep国内源 ==="
sudo rosdep init || true

# 替换rosdistro镜像源为清华大学源
ROSDEP_PY="/etc/ros/rosdep/sources.list.d/20-default.list"
if [ -f "$ROSDEP_PY" ]; then
    sudo sed -i 's|https://raw.githubusercontent.com/ros/rosdistro/master|https://mirrors.tuna.tsinghua.edu.cn/rosdistro|g' "$ROSDEP_PY"
fi

# 更新rosdep
rosdep update || echo "rosdep更新失败，继续执行"

# 安装控制系统相关ROS2包
echo "=== 安装控制系统ROS2包 ==="
sudo apt install -y ros-jazzy-ros2-control ros-jazzy-ros2-controllers ros-jazzy-hardware-interface ros-jazzy-xacro

# 安装视觉相关ROS2包
echo "=== 安装视觉相关ROS2包 ==="
sudo apt install -y ros-jazzy-vision-msgs ros-jazzy-camera-calibration ros-jazzy-image-transport-plugins ros-jazzy-theora-image-transport ros-jazzy-compressed-depth-image-transport ros-jazzy-compressed-image-transport ros-jazzy-camera-ros

# 安装工具和接口包
echo "=== 安装工具和接口包 ==="
sudo apt install -y ros-jazzy-foxglove-bridge ros-jazzy-joy-linux ros-jazzy-teleop-twist-joy ros-jazzy-ros-testing

# 安装Rust环境
echo "=== 安装Rust环境 ==="
if ! command -v rustc &> /dev/null; then
    curl --proto '=https' --tlsv1.2 -sSf https://sh.rustup.rs | sh -s -- -y
    source "$HOME/.cargo/env"
    # 配置Rust国内源
    cat > ~/.cargo/config.toml << EOF
[source.crates-io]
replace-with = 'ustc'

[source.ustc]
registry = "sparse+https://mirrors.ustc.edu.cn/crates.io-index/"
EOF
fi

# 构建ROS2工作区
echo "=== 构建ROS2工作区 ==="
cd "$SCRIPT_DIR/ros2_ws"
if [ -f "build.sh" ]; then
    bash build.sh
else
    echo "=== 直接使用colcon构建ROS2工作区 ==="
    colcon build --symlink-install
fi

# 设置环境变量
echo "=== 设置环境变量 ==="
if ! grep -q "source $SCRIPT_DIR/ros2_ws/install/setup.bash" ~/.bashrc; then
    echo "source $SCRIPT_DIR/ros2_ws/install/setup.bash" >> ~/.bashrc
    echo 'export RCUTILS_COLORIZED_OUTPUT=1' >> ~/.bashrc
fi

# 为脚本添加执行权限
echo "=== 设置脚本执行权限 ==="
# 只设置存在的文件的权限
if [ -f "$SCRIPT_DIR/robot/utils/robot.sh" ]; then
    chmod +x "$SCRIPT_DIR/robot/utils/robot.sh"
fi
if [ -f "$SCRIPT_DIR/pupper-rs/run_gui.sh" ]; then
    chmod +x "$SCRIPT_DIR/pupper-rs/run_gui.sh"
fi
if [ -f "$SCRIPT_DIR/scripts/animation_editor/main.py" ]; then
    chmod +x "$SCRIPT_DIR/scripts/animation_editor/main.py"
fi

# 安装动画编辑器依赖
echo "=== 安装动画编辑器依赖 ==="
pip install -i https://pypi.tuna.tsinghua.edu.cn/simple plotly --break-system-packages

echo "=== 环境配置完成！ ==="
echo "请重启终端以应用所有环境变量"
echo "要启动机器人控制：cd robot && ./robot.sh"
echo "要启动GUI界面：cd pupper-rs && ./run_gui.sh"
echo "要运行动画编辑器：cd scripts/animation_editor && python main.py"