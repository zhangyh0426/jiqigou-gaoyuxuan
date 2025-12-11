## 场景与目标
- 在 ROS2 环境中启动能发布 `map` 坐标系的节点，使 RViz 的 `Fixed Frame=map` 不再报错。
- 支持两种模式：建图（SLAM）与定位（AMCL/Nav2）。

## 依赖与约定
- 依赖：`slam_toolbox`（建图）、`nav2_bringup` + `amcl`（定位）、`tf2_ros`、`tf2_tools`。
- 约定帧名：`base_frame:=pigu_link`，`odom_frame:=odom`，`global_frame:=map`。

## 将要新增/修改的文件
- 新增 `launch/mapping_slam_toolbox.launch.py`：启动 `slam_toolbox` 在线建图，参数化 `scan_topic`、`base_frame`、`odom_frame`。
- 新增 `launch/localization_nav2_amcl.launch.py`：使用 `nav2_bringup` 启动导航栈并启用 `amcl`，参数化 `map` 路径与帧名。
- 新增（可选）`config/slam_params.yaml`：自定义 `slam_toolbox` 参数（如扫描频率、优化器）。
- 新增（可选）`rviz/map_view.rviz`：固定帧为 `map`，默认加载 `TF/Map/LaserScan` 显示项。
- 修改 `package.xml`：加入 `slam_toolbox`、`nav2_bringup`、`tf2_ros`、`tf2_tools` 依赖。
- 修改 `CMakeLists.txt`：安装 `launch`、`config`、`rviz` 目录以便共享。

## 启动与使用
- 建图模式（在线 SLAM）：
  - `ros2 launch jiqigou_ceshi_four_exo mapping_slam_toolbox.launch.py scan_topic:=<your_scan_topic> base_frame:=pigu_link odom_frame:=odom`
  - 在 RViz 将 `Fixed Frame` 设为 `map`，添加 `Map`（OccupancyGrid）、`TF`、`LaserScan`。
- 定位模式（AMCL/Nav2）：
  - `ros2 launch jiqigou_ceshi_four_exo localization_nav2_amcl.launch.py map:=<path_to_your_map> base_frame:=pigu_link odom_frame:=odom global_frame:=map`
  - 在 RViz 将 `Fixed Frame` 设为 `map`，添加 `TF`、`Map`、`Path`、`Pose`。
- （可选）当暂时无 SLAM/AMCL 但需消除错误：发布静态变换以打通树
  - `ros2 run tf2_ros static_transform_publisher 0 0 0 0 0 0 map odom`

## 验证与排错
- TF 连通：`ros2 run tf2_tools view_frames` 确认 `map -> odom -> pigu_link` 存在并连通。
- 话题/节点：`ros2 topic list`、`ros2 node list` 检查 SLAM/AMCL/Nav2 是否在发布 `/map` 与 TF。
- RViz：`Global Options > Fixed Frame=map`；`TF/Map/LaserScan` 显示正常，无 `No transform` 报错。
- WSL/显示：确保 Windows X Server 运行、`DISPLAY=:0`（或 `<Windows_IP>:0`），必要时使用软件渲染环境变量。

## 交付结果
- 两个可直接使用的 ROS2 启动文件（建图/定位）。
- 可选的 `map` 视图 RViz 配置文件与 SLAM 参数文件。
- 包配置更新，`get_package_share_directory` 能找到所需资源。
- 端到端验证，确保 RViz 在 `Fixed Frame=map` 下工作正常。