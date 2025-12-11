# PupperV3 Monorepo — 学习与使用指南

本仓库是一个面向“类四足机器人（Pupper 系列）”的 ROS2 多包单体仓库（monorepo）。目标是在真实机器人与仿真环境中实现：模型可视化、坐标系管理、控制器（传统与神经网络）、感知（目标检测/跟踪）、视觉伺服、SLAM/定位导航，以及与外部交互（WebSocket/LLM）。

## 项目总览
- 机器人模型与可视化：URDF、meshes、RViz 配置与显示
- 坐标系与 TF 链：`map → odom → base_link/pigu_link`，静态/动态变换发布
- 控制器：基于 `ros2_control` 的控制插件（传统与神经网络推理）
- 感知与行为：目标检测（Hailo/YOLO）、视觉伺服（Person Follower）、速度指令复用
- 仿真与策略：Mujoco 仿真、强化学习策略集成（RTNeural/JAX/PyTorch 导出）
- 系统桥接：WebSocket 与 LLM 控制集成

```
-------------------+        +------------------+        +---------------------+
|  Sensors (Camera) | -----> |  Perception (AI) | -----> |  Behaviors (Follower)|
-------------------+        +------------------+        +---------------------+
            |                            |                          |
            +--------->  /cmd_vel  ------+                          |
                                      +-----------------------------+
                                      |   ros2_control controllers  |
                                      +--------------+--------------+
                                                     |
                                                     v
                                            Hardware Interface / Sim
```

## 目录结构（关键）
- `ros2_ws/src/jiqigou_ceshi_four_exo/`：当前接入的机器狗模型包（URDF、RViz、launch）
  - `description/urdf/pkg_jiqigou_ceshi_four_exo.urdf`（模型/关节/材质）
  - `launch/display_model.launch.py`（加载 URDF、静态 TF、RViz）（ros2_ws/src/jiqigou_ceshi_four_exo/launch/display_model.launch.py:22-28,45-49）
  - `rviz/robot_view.rviz`（Fixed Frame=`pigu_link`），`rviz/map_view.rviz`（Fixed Frame=`map`）
- 控制器
  - `ros2_ws/src/real2sim_controller/`（传统控制器，安全机制）（ros2_ws/src/real2sim_controller/src/real2sim_controller.cpp:1）
  - `ros2_ws/src/neural_controller/`（神经控制器，RTNeural 推理）（ros2_ws/src/neural_controller/CMakeLists.txt:1-28）
- 感知与行为
  - `ros2_ws/src/hailo/hailo/hailo_detection.py`（目标检测/跟踪，YOLO/Hailo）（ros2_ws/src/hailo/hailo/hailo_detection.py:1-42）
  - `ros2_ws/src/person_follower/person_follower/person_follower_node.py`（视觉伺服追踪）（ros2_ws/src/person_follower/person_follower/person_follower_node.py:1-30）
- 仿真
  - `ros2_ws/src/pupper_mujoco_sim/`（Mujoco 仿真，硬件接口/节点）
- 系统桥接
  - `ros2_ws/src/llm_websocket_server/`（WebSocket-ROS2 桥）（ros2_ws/src/llm_websocket_server/README.md:1-40）
  - `ros2_ws/src/openai_bridge/openai_bridge/ros_node.py`（与 LLM 控制集成）（ros2_ws/src/openai_bridge/openai_bridge/ros_node.py:100-122）

## 技术栈与关键组件
- ROS2 基础：节点、话题（`/cmd_vel`、`/robot_description`、`/tf`）、参数、Launch 文件
- TF2：静态/动态变换；`map/odom/base_link/pigu_link` 坐标系组织；RViz 固定帧选择（模型视角用 `pigu_link`，地图视角用 `map`）
- ros2_control：控制器插件（`controller_interface`）、硬件接口（`hardware_interface`）、`pluginlib` 导出
- RTNeural：实时神经推理库；GRU/RNN 支持、SIMD 后端（Eigen/xsimd）（ros2_ws/src/neural_controller/modules/RTNeural/RTNeural/gru/gru.h:1-18）
- 视觉与AI：YOLO（Ultralytics）、Hailo SDK、`vision_msgs`；`cv_bridge` 图像转换
- SLAM/定位（建议外部安装）：`slam_toolbox`、`nav2_bringup + amcl`（在本仓库提供了 `map` 视图验证的静态 TF）
- 仿真：Mujoco（需对应版本与依赖）；脚手架见 `pupper_mujoco_sim`

## 快速使用
- 模型展示（`pigu_link` 视角）
  - 运行脚本：
    - `wsl bash -lc '/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/scripts/open_model.sh'`
  - 启动内容：`robot_state_publisher` + 静态 TF `pigu_link → base_link` + `rviz2`（加载 `robot_view.rviz`）
- 地图视角验证（`map` 视角）
  - `ros2 launch jiqigou_ceshi_four_exo rviz_map.launch.py`（发布静态 TF `map → pigu_link`，加载 `map_view.rviz`）
- 构建：
  - `cd ros2_ws && source /opt/ros/${ROS_DISTRO}/setup.bash && colcon build --packages-select jiqigou_ceshi_four_exo`

## 坐标系与 RViz 配置
- 模型根帧：`pigu_link`（ros2_ws/src/jiqigou_ceshi_four_exo/description/urdf/pkg_jiqigou_ceshi_four_exo.urdf:8）
- 固定帧选择：
  - 模型预览：RViz `Fixed Frame=pigu_link`（`robot_view.rviz`）
  - 地图视角：RViz `Fixed Frame=map`（`map_view.rviz`），需要 `map → odom → base_link/pigu_link` 的 TF 链（本仓库提供静态 `map → pigu_link` 做验证）
- 静态 TF：
  - `pigu_link → base_link`：`display_model.launch.py` 中加入（ros2_ws/src/jiqigou_ceshi_four_exo/launch/display_model.launch.py:22-28,45-49）
  - `map → pigu_link`：`rviz_map.launch.py` 中加入（ros2_ws/src/jiqigou_ceshi_four_exo/launch/rviz_map.launch.py:1-54）

## 控制器与算法层
- 传统控制（real2sim_controller）
  - 观察/动作映射、归一化、启动回位、安全急停（速度/姿态阈值）（ros2_ws/src/real2sim_controller/README.md:20-37）
  - 插件导出与参数生成：`generate_parameter_library`、`pluginlib_export_plugin_description_file`（ros2_ws/src/real2sim_controller/CMakeLists.txt:1-28,49-61）
- 神经控制（neural_controller）
  - RTNeural 推理（GRU/RNN），SIMD 优化（Eigen/xsimd），实时控制环避免阻塞（ros2_ws/src/neural_controller/modules/RTNeural/RTNeural/common.h:84-106）
  - 模型导入（Torch 导出 JSON）、策略下载与加载（W&B 集成）（ros2_ws/src/neural_controller/README.md:48-64）
- 视觉伺服（person_follower）
  - 接收检测框并输出 `/cmd_vel`，控制位移/转向；调参与安全启动/停止（ros2_ws/src/person_follower/person_follower/person_follower_node.py:1-30）

## 感知管线（Hailo/YOLO）
- YOLO 推理（Ultralytics）与 Hailo SDK 加速（可选）
- 输入：`sensor_msgs/Image`；输出：`vision_msgs/Detection2DArray`、可视化 Marker（ros2_ws/src/hailo/hailo/hailo_detection.py:1-42）
- 畸变校正与坐标转换：`fisheye_utils`

## 仿真与策略集成
- Mujoco 仿真：`pupper_mujoco_sim`（硬件接口或节点模式，见 README 用法）
- 策略训练脚手架：`ai/rl/pupper_mjx_rl_training.py`（仓库内训练与模型管理示例）（ai/rl/pupper_mjx_rl_training.py:99-130）

## 学习路径（建议）
- 入门（1–2周）
  - ROS2 基础（节点/话题/TF/Launch/参数）、RViz 使用
  - 跑通模型显示与 TF 链；理解 `Fixed Frame` 与 `map/odom/base_link/pigu_link`
- 进阶（2–4周）
  - 使用 `real2sim_controller` 实现最小控制器；仿真跑通；引入 `cmd_vel` 控制
  - 接入 `neural_controller`：导出简单 RNN/GRU 模型至 RTNeural 并在控制环中推理
  - 运行 Hailo/YOLO 管线，叠加检测结果在 RViz
- 高阶（4–8周）
  - SLAM（`slam_toolbox`）与定位（`nav2+amcl`）整合；地图坐标系下的导航
  - 视觉伺服调参，鲁棒性与延迟补偿；实时系统优化（锁、内存、优先级）

## 常见问题与排查
- RViz 固定帧错误（`Frame [base_link] does not exist`）
  - 模型根帧为 `pigu_link`；选择 `pigu_link` 或在 `display_model` 中启用静态 `pigu_link→base_link`（已默认启用）
- Qt/xcb 显示错误（WSL）
  - 确认 Windows X Server 运行；在 WSL 中设置 `DISPLAY=:0`、`LIBGL_ALWAYS_SOFTWARE=1`、`MESA_GL_VERSION_OVERRIDE=3.3`
- TF 链不连通
  - 检查 `ros2 run tf2_tools view_frames`；发布必要的静态/动态 TF；统一帧名

## 关键命令速查
- 构建与环境：
  - `source /opt/ros/${ROS_DISTRO}/setup.bash`
  - `cd ros2_ws && colcon build --symlink-install`
  - `source ros2_ws/install/setup.bash`
- 显示模型（pigu_link）：
  - `ros2 launch jiqigou_ceshi_four_exo display_model.launch.py`
- 验证 map 视角（静态TF）：
  - `ros2 launch jiqigou_ceshi_four_exo rviz_map.launch.py`
- TF 工具：
  - `ros2 run tf2_tools view_frames`
  - `ros2 run tf2_ros static_transform_publisher 0 0 0 0 0 0 map odom`

## 贡献与维护
- 保持 ROS2 约定的目录结构：`description/`、`launch/`、`rviz/`、`package.xml`、`CMakeLists.txt`
- 代码风格与安全：控制环中避免阻塞与动态分配；不在仓库中写入密钥；日志分级清晰

---
若需要，我可以为 `slam_toolbox` 与 `nav2+amcl` 添加一键启动文件与参数模板，并将 RViz 场景（`Fixed Frame=map`）自动加载，以实现地图坐标系下的端到端演示与调试。
