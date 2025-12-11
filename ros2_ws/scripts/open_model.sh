#!/usr/bin/env bash
set -eo pipefail

export DISPLAY=:0
export QT_X11_NO_MITSHM=1
export LIBGL_ALWAYS_SOFTWARE=1
export MESA_GL_VERSION_OVERRIDE=3.3
export GDK_BACKEND=x11
unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY || true

WS="/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws"
cd "$WS"

if [ -f "/opt/ros/jazzy/setup.bash" ]; then
  source /opt/ros/jazzy/setup.bash
elif [ -f "/opt/ros/humble/setup.bash" ]; then
  source /opt/ros/humble/setup.bash
else
  echo "ROS 2 not found in /opt/ros" >&2
  exit 1
fi

colcon build --packages-select jiqigou_ceshi_four_exo
source install/setup.bash
ros2 launch jiqigou_ceshi_four_exo display_model.launch.py
