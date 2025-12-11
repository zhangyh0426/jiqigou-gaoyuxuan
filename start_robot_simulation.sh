#!/bin/bash

echo "=== PupperV3 机器人模拟启动脚本 ==="

# 设置颜色
GREEN="\033[0;32m"
YELLOW="\033[1;33m"
RED="\033[0;31m"
NC="\033[0m" # No Color

# 检查ROS2环境
echo -e "\n${YELLOW}1. 加载ROS2环境...${NC}"
source /opt/ros/jazzy/setup.bash

# 自愈显示环境变量（始终覆盖为可达的 Windows 主机）
HOST_IP=$(grep -m1 -oP '(?<=nameserver )[\d.]+' /etc/resolv.conf)
if [ -z "$HOST_IP" ]; then
  HOST_IP=$(ip route | awk '/default/ {print $3}')
fi
export DISPLAY=${HOST_IP}:0.0
export QT_X11_NO_MITSHM=1
export LIBGL_ALWAYS_INDIRECT=1

# 检查RViz
echo -e "\n${YELLOW}2. 检查RViz...${NC}"
if which rviz2 &> /dev/null; then
    echo -e "${GREEN}✓ RViz已安装并可用${NC}"
else
    echo -e "${RED}✗ RViz未找到，请安装：sudo apt install ros-jazzy-rviz2${NC}"
    exit 1
fi

# 检查机器人工作空间
echo -e "\n${YELLOW}3. 加载机器人工作空间...${NC}"
cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws

if [ -f "install/setup.bash" ]; then
    source install/setup.bash
    echo -e "${GREEN}✓ 成功加载工作空间${NC}"
else
    echo -e "${YELLOW}⚠️  工作空间未构建，正在尝试构建...${NC}"
    if [ -f "build.sh" ]; then
        bash build.sh
        if [ $? -eq 0 ]; then
            source install/setup.bash
            echo -e "${GREEN}✓ 构建成功并加载工作空间${NC}"
        else
            echo -e "${RED}✗ 构建失败，请检查错误信息${NC}"
            exit 1
        fi
    else
        echo -e "${RED}✗ 未找到构建脚本，请手动构建${NC}"
        exit 1
    fi
fi

# 启动机器人模型
echo -e "\n${YELLOW}4. 启动机器人模型和RViz...${NC}"
echo -e "${GREEN}提示：在RViz中，可以使用'Add'按钮添加'Display'来查看更多内容${NC}"
echo -e "${GREEN}关节控制：使用'Joint State Publisher GUI'中的滑块来控制机器人关节${NC}"
echo -e "\n${YELLOW}正在启动...${NC}"

# 启动模型显示
ros2 launch pupper_v3_description display_model.launch.py
