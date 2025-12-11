## 场景与根因识别
- 当前仓库使用 ROS2，机器人模型包为 `jiqigou_ceshi_four_exo`，URDF 根链接为 `pigu_link`（ros2_ws/src/jiqigou_ceshi_four_exo/description/urdf/pkg_jiqigou_ceshi_four_exo.urdf:8）。
- 仅展示机器人模型时，`Fixed Frame` 应设置为已存在的根/基坐标系（例如 `pigu_link`），而不是 `map`。
- 在 SLAM/定位导航场景，`Fixed Frame` 应为 `map`，并确保存在 `map -> odom -> base`（或 `pigu_link`）的 TF 变换链。

## 基础环境校验
- Source ROS2 环境：`source /opt/ros/${ROS_DISTRO}/setup.bash`
- X Server（Windows）必须运行且允许来自 WSL 的连接；WSL 中 `DISPLAY` 建议配置为 `:0` 或 Windows IP `a.b.c.d:0`。
- 验证：`ros2 doctor`、`ros2 topic list`、`ros2 node list`。

## 机器人模型展示（无地图）修复步骤
1. 启动模型发布：使用现有启动（ros2_ws/src/jiqigou_ceshi_four_exo/launch/display_model.launch.py:1-43），保证 `robot_state_publisher` 正常发布 `/robot_description` 与 TF。
2. RViz 修复：
   - Global Options > `Fixed Frame` 设置为 `pigu_link`。
   - 添加 `TF` 与 `RobotModel` 显示，确认树与模型正常。
3. 若存在里程计/传感器在 `odom` 或其他框架下，可发布静态变换：
   - `ros2 run tf2_ros static_transform_publisher 0 0 0 0 0 0 odom pigu_link`
   - 或按实际命名修改父子帧，确保树连通。

## 建图模式（ROS2 SLAM）修复步骤
- 使用 `slam_toolbox`（ROS2 等价于 ROS1 gmapping）：
  - 在线建图：`ros2 launch slam_toolbox online_async_launch.py slam_params_file:=<你的参数文件>`
  - 订阅激光：`scan:=<your_scan_topic>`；基坐标系：`base_frame:=pigu_link`（或你的基帧名）；里程计帧：`odom_frame:=odom`。
- RViz：
  - `Fixed Frame` 设为 `map`。
  - 添加 `TF`、`Map`（OccupancyGrid）、`LaserScan` 显示，检查坐标系匹配。

## 定位模式（ROS2 AMCL/Nav2）修复步骤
- 使用 `nav2_bringup` 与 `amcl`：
  - 启动：`ros2 launch nav2_bringup bringup_launch.py use_amcl:=True map:=<path_to_your_map>`
  - 关键参数（按你的机器人命名调整）：`base_frame`/`base_frame_id:=pigu_link`，`odom_frame:=odom`，`global_frame:=map`。
- RViz：
  - `Fixed Frame` 设为 `map`；确认 `PoseArray/TF/Path`、`Map` 正常显示。

## RViz 配置与启动优化
- 将 RViz 的 `Fixed Frame` 与常用显示项保存为配置文件（例如 `robot_view.rviz`）。
- 在启动文件中为 `rviz2` Node 添加 `arguments=['-d', <rviz_cfg_path>]`，确保每次启动自动加载正确配置（ros2_ws/src/jiqigou_ceshi_four_exo/launch/display_model.launch.py:14-22 可添加）。

## 验证与排查
- TF 验证：
  - `ros2 run tf2_tools view_frames` 生成 TF 图；确认存在并连通 `map -> odom -> pigu_link`（地图场景）或以 `pigu_link` 为根（模型场景）。
  - `ros2 topic echo /tf` 与 `/tf_static`，检查是否持续发布，帧名是否一致。
- 话题与节点：`ros2 topic list`、`ros2 node list`，确认 SLAM/AMCL/Nav2 等节点已启动。
- RViz 显示：Global Options > `Fixed Frame` 正确；`TF`、`RobotModel`、`Map`、`LaserScan` 等显示项坐标系一致。
- 常见错误处理：
  - `No transform from [...] to [...]`：发布相应静态/动态 TF，修正帧名。
  - `map` 不更新：检查 SLAM/AMCL 是否在运行且发布 `/map` 与 `map->odom`。
  - Qt/xcb 显示错误（WSL）：确认 X Server、`DISPLAY`、软件渲染变量已设置。

## 成功标准
- 模型场景：`pigu_link` 为 Fixed Frame，TF 树完整，`RobotModel` 与 `TF` 显示正常无错误。
- 建图/定位场景：`map` 为 Fixed Frame，存在 `map->odom->pigu_link` 变换链，地图/定位/路径显示正确，TF 无缺失。