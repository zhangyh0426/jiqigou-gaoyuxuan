## 项目概览
- 仓库包含一个 ROS2 工作空间 `ros2_ws`，内有多包：模型描述、控制、MuJoCo 模拟等；其中 `pupper_v3_description` 是标准的 ROS2 机器人描述包，结构完整（URDF/Xacro、Meshes、Launch）。
- 同时存在一个 ROS1 风格的包 `fangzhen`（中文名“学习机器狗测试仿真”），使用 XML launch 和 Gazebo 典型接口，适合 ROS1 运行。
- 现有模型展示路径示例：在 ROS2 中通过 `robot_state_publisher` + `joint_state_publisher_gui` + `rviz2` 启动（参考 `ros2_ws/src/pupper_v3_description/launch/display_model.launch.py:11` 构建 URDF 路径，以及 `ros2_ws/src/pupper_v3_description/launch/display_model.launch.py:36` 启动 `robot_state_publisher`）。在 ROS1 中，Gazebo 通过 `fangzhen/launch/gazebo.launch:13` 的 `spawn_model` 加载 URDF。

## 集成目标
- 下载并引入 `openai/roboschool` 仓库中 `models_robot/atlas_description`（版本 `1.0.49`）的 URDF 与 Meshes。
- 为 Atlas 创建一个新的 ROS2 描述包 `atlas_description`，可在 RViz2 中交互查看；保留原始目录结构以减少路径适配。
- 可选：提供 ROS1 Gazebo 启动（基于现有 `fangzhen` 模式）；进一步可选：MuJoCo 兼容转换（后续迭代）。

## 获取 Atlas 模型
- 目录包含：`materials/textures`、`meshes_v3`、`meshes_unplugged`、`urdf`（提交信息显示“Atlas 自碰撞可用”）。
- 获取方式（二选一）：
  - 方法 A（稀疏检出，仅拉取所需目录）：
    - `git clone --depth=1 --branch 1.0.49 https://github.com/openai/roboschool.git`
    - `cd roboschool`
    - `git sparse-checkout init --cone`
    - `git sparse-checkout set roboschool/models_robot/atlas_description`
  - 方法 B（完整下载后拷贝）：`git clone --branch 1.0.49` 或 Github 网页下载 ZIP，然后仅复制 `atlas_description` 子树。

## ROS2 包结构与文件放置
- 新建 `ros2_ws/src/atlas_description/`，采用与 `pupper_v3_description` 相同的布局：
  - `description/urdf/`：放置 Atlas 的主 URDF 文件（例如 `atlas.urdf`）；必要时维护相对 mesh 路径。
  - `description/meshes/`：放置 `meshes_v3` 内容（保留原始层级）；如原仓库使用 `materials/textures` 则以同名子目录放在 `description/`。
  - `launch/`：
    - `display_model.launch.py`：仿照 `ros2_ws/src/pupper_v3_description/launch/display_model.launch.py:11` 读取 URDF；仿照 `ros2_ws/src/pupper_v3_description/launch/display_model.launch.py:36`、`:46`、`:26` 启动三个节点。
    - `robot_state_publisher.launch.py`、`rviz_only.launch.py`：按需复用现有模板并指向 Atlas。
  - 顶层：`package.xml`、`CMakeLists.txt`（复制并调整包名与依赖）。
- 依赖声明：`ament_cmake`、`robot_state_publisher`、`joint_state_publisher_gui`、`rviz2`；若使用 Xacro 则添加 `xacro`。

## 路径与资源引用适配
- 确认 URDF 中 mesh 引用前缀：若为相对路径，保证与 `description/meshes` 对齐；若为 `package://` 风格，批量替换为 `package://atlas_description/...`。
- 纹理与材质：在 `materials/textures` 的相对路径保持不变；若 URDF 使用 Collada (`.dae`) 材质映射，保留原目录并确保 RViz 能解析。
- 自碰撞：Atlas 模型启用自碰撞可能影响交互性能，可在必要时提供“无自碰撞”变体（后续优化）。

## 启动与验证（ROS2）
- 构建：在工作站（WSL/Windows）运行 `colcon build`，完成后 `source ros2_ws/install/setup.bash`。
- 启动：`ros2 launch atlas_description display_model.launch.py`，确认：
  - RViz2 打开，模型显示正常（骨架与视觉 mesh 均可见）。
  - `joint_state_publisher_gui` 可交互驱动各关节。
  - `robot_state_publisher` 正常发布 TF。
- 参考现有实现：`ros2_ws/src/pupper_v3_description/launch/display_model.launch.py:21` 的 RViz 配置引用可直接复用为 Atlas 专用 RViz 配置。

## Gazebo（ROS1）可选集成
- 复用 `fangzhen/launch/gazebo.launch` 模式：
  - 在 `fangzhen/launch/gazebo.launch:13` 的 `-file` 参数改为 Atlas URDF 路径（或新增一个 `gazebo_atlas.launch`）。
  - 保持 `tf_footprint_base` 与 `spawn_model` 节点不变，快速在空世界中加载 Atlas。
- 注意：该路径为 ROS1 风格，需在 ROS1 环境或桥接下运行。

## MuJoCo（可选后续）
- 若需在 `pupper_mujoco_sim` 使用 Atlas，需要将 URDF 转换为 MuJoCo XML 并适配控制接口；参考 `ros2_ws/src/pupper_v3_description/description/mujoco_xml` 的分层与参数模板进行迁移。

## 风险与注意事项
- Mesh 路径大小写与分隔符在 Windows 上需严格一致；建议统一到 `description/meshes` 并保持小写路径。
- RViz/Collada 材质可能存在相对纹理路径解析问题，需在首次启动时检查并修正。
- URDF 的惯性参数与自碰撞设置会影响交互性能，必要时提供轻量化可视化 URDF。

## 交付内容
- 新的 ROS2 包 `atlas_description`（URDF、Meshes、Launch、包配置）。
- 可在 RViz2 直接查看和交互的 Atlas 模型；可选提供 ROS1 Gazebo 启动脚本。

请确认以上方案；确认后我将按计划创建包、复制资源、适配路径、添加启动并验证运行效果。