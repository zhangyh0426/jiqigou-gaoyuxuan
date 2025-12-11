#!/bin/bash

echo "=== ROS2 and RViz Configuration Checker ==="

# Check if RViz is installed
echo "\n1. Checking RViz installation..."
which rviz2 && echo "RViz is installed" || echo "RViz is NOT installed"

# Check robot model file
echo "\n2. Checking robot model file..."
MODEL_PATH="/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/pupper_v3_description/description/urdf/pupper_v3.edited.fixed.urdf"
if [ -f "$MODEL_PATH" ]; then
    echo "Robot model file exists at: $MODEL_PATH"
else
    echo "Robot model file NOT found!"
fi

# Check RViz config file
echo "\n3. Checking RViz config file..."
RVIZ_CONFIG="/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/pupper_v3_description/description/pupper_v3.rviz"
if [ -f "$RVIZ_CONFIG" ]; then
    echo "RViz config file exists at: $RVIZ_CONFIG"
else
    echo "RViz config file NOT found!"
fi

echo "\n=== Instructions to start simulation ==="
echo "To launch RViz and view the NEW robot model, run these commands in WSL terminal:"
echo "cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws"
echo "source /opt/ros/jazzy/setup.bash || source /opt/ros/humble/setup.bash"
echo "colcon build --packages-select gaoyuxuan_display --symlink-install && source install/setup.bash"
echo "ros2 launch gaoyuxuan_display display_model.launch.py"
