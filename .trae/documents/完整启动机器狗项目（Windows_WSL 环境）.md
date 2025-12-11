## 项目结构概览
- ROS2 工作空间：`ros2_ws`（多包：模型描述、控制、MuJoCo 等），统一用 `colcon` 构建（参考 `ros2_ws/build.sh:8`）。
- 模型展示：`pupper_v3_description` 包提供 RViz2 展示与关节交互（参考 `ros2_ws/src/pupper_v3_description/launch/display_model.launch.py:36`、`:46`）。
- Windows 启动器：`run_robot_simulation_simple.bat` 会自动启动 X Server，并通过 WSL 运行 `start_robot_simulation.sh`（参考 `run_robot_simulation_simple.bat:22`、`:58`）。
- WSL 启动脚本：`start_robot_simulation.sh` 加载 ROS2，构建或加载工作空间，最后启动 RViz2 与模型展示（参考 `start_robot_simulation.sh:13`、`:33`、`:55`）。

## 前置环境（Windows + WSL）
- 安装并启动 VcXsrv（X Server）：首次运行可用 `run_robot_simulation_simple.bat` 自动拉起；若失败，参考 `X_SERVER_SETUP_GUIDE.md`。
- 安装 WSL（Ubuntu）：在管理员 CMD 执行 `wsl --install`；确保 WSL 正常可用（`run_robot_simulation_simple.bat:30` 会自检）。
- 在 WSL 中安装 ROS2 Jazzy 与开发工具：
  - 安装 ROS2：参考 `install_ros2_wsl.sh` 或官方指南；确保存在 `/opt/ros/jazzy`（`start_robot_simulation.sh:13` 会 source）。
  - 安装构建工具：`sudo apt install python3-colcon-common-extensions build-essential cmake`。
  - 安装 RViz2：`sudo apt install ros-jazzy-rviz2`（`start_robot_simulation.sh:20` 未找到会报错）。

## 一键启动（推荐）
- 在 Windows 上双击运行：`run_robot_simulation_simple.bat`
  - 自动启动并等待 X Server（`run_robot_simulation_simple.bat:22`、`:27`）。
  - 自动通过 WSL 设置 `DISPLAY` 并调用：`bash start_robot_simulation.sh`（`run_robot_simulation_simple.bat:58`）。
  - 脚本在 WSL 内会：加载 ROS2 → 构建或加载工作空间 → 启动 RViz2 与模型（`start_robot_simulation.sh:13`、`:33`、`:55`）。

## 手动启动（WSL 终端）
- 启动 X Server（Windows）：确保 `vcxsrv.exe` 正在运行，并允许防火墙访问。
- 在 WSL 终端执行：
  - 设置显示：`export DISPLAY=<Windows_IP>:0.0`（批处理会自动检测；可手动执行）。
  - 进入工作区：`cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws`
  - 加载 ROS2：`source /opt/ros/jazzy/setup.bash`
  - 构建工作区（若未构建）：`bash build.sh`（参考 `ros2_ws/build.sh:8`）。
  - 加载工作区：`source install/setup.bash`
  - 启动模型与 RViz2：`ros2 launch pupper_v3_description display_model.launch.py`（参考 `start_robot_simulation.sh:55`）。

## 模型与功能
- RViz2 将显示 Pupper V3 模型；可添加/调整 Display（TF、RobotModel 等）。
- `joint_state_publisher_gui` 提供关节滑块交互（`ros2_ws/src/pupper_v3_description/launch/display_model.launch.py:46`）。
- `robot_state_publisher` 发布 TF（`ros2_ws/src/pupper_v3_description/launch/display_model.launch.py:36`）。

## 常见问题与排查
- `colcon` 未找到：在 WSL 安装 `python3-colcon-common-extensions`。
- RViz2 未找到：安装 `ros-jazzy-rviz2`；启动脚本会检查（`start_robot_simulation.sh:17`）。
- GUI 不显示：检查 VcXsrv 正在运行、Windows 防火墙允许、`DISPLAY` 指向 Windows IP（批处理已自动设置）。
- 权限问题：确保 WSL 用户对 `ros2_ws` 目录有读写权限。

## 可选：启动 Atlas 模型
- 已集成 `atlas_description` 包（URDF 与资源已放入 `ros2_ws/src/atlas_description`）。
- 在 WSL 中构建后可启动：`ros2 launch atlas_description display_model.launch.py`。
- Atlas URDF 文件：`ros2_ws/src/atlas_description/description/urdf/atlas_v4_with_multisense.urdf`。

## 验证步骤
- Windows 运行批处理后，WSL 控制台应打印：ROS2 与工作区加载成功、RViz2 启动，模型显示。
- 在 RViz2 中添加 `TF` 和 `RobotModel` 检查关节与连杆；打开 `joint_state_publisher_gui` 验证关节交互。

确认后我将按此流程执行环境准备与启动，并在失败路径上自动补救（安装缺失组件、修复显示设置），直到模型成功运行并在 RViz2 中可交互。