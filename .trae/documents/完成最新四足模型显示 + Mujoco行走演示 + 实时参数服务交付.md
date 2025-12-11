## 交付目标
- 将最新四足模型（`gaoyuxun_jiqigou_one_exo`）规范化为ROS2包，RViz完美显示，Fixed Frame正确。
- 启动Mujoco仿真，启用`forward_position/kp/kd`控制器，运行`simple_stand_walk.py`，看到稳定直走。
- 提供实时参数接口：`/stand_walk_set_params`服务与`/stand_walk_params`话题，两者均带安全夹紧。
- 提供“超稳定”参数预设并演示如何注入。

## 模型规范化与显示
- 创建ROS2包`gaoyuxun_jiqigou_one_exo`（放入`ros2_ws/src`），包含：
  - `package.xml`与`CMakeLists.txt`，安装`description/urdf`与`description/meshes`。
  - 将URDF中的`package://gaoyuxun_jiqigou_one_exo/...`资源路径保持一致并确保文件已安装。
- URDF健壮性修复：
  - 继续扫描并修复“重复关节名/非法惯性”等潜在问题；使用`check_urdf`验证。
- 新增显示启动文件`gaoyuxuan_display/launch/display_model.launch.py`：
  - 加载`robot_description`，启动`robot_state_publisher`与`joint_state_publisher_gui`。
  - 发布静态TF：`map -> gaoyuxuan_jiqigou_link`，RViz默认Fixed Frame设为`map`或直接设为`gaoyuxuan_jiqigou_link`。
  - 自带RViz配置文件，打开即可“完美显示”。

## Mujoco仿真与行走
- 保持并确认以下内容已存在且启用：
  - `ros2_ws/src/pupperv3_mujoco_sim/launch/test_hw_interface.yaml`包含`forward_kp_controller`与`forward_kd_controller`，接口名`kp/kd`。
  - `ros2_ws/src/pupperv3_mujoco_sim/launch/test_hw_interface.launch.py`在`joint_state_broadcaster`后spawn三类forward控制器。
- 启动仿真：`ros2 launch pupper_mujoco_sim test_hw_interface.launch.py`。
- 运行控制器：`python3 simple_stand_walk.py`（脚本自动`stand`，延时后`walk`）。
- 观察关节命令发布到：`/forward_position_controller/commands`、`/forward_kp_controller/commands`、`/forward_kd_controller/commands`。

## 实时参数接口与“超稳定”参数
- 服务接口（已在`simple_stand_walk.py`实现）：`/stand_walk_set_params`（类型：`rcl_interfaces/srv/SetParameters`）。
  - 可设置：`kp,kd,gait_frequency,gait_amplitude,lift_ratio,transition_rate,ramp_time,abduction_offset_scale`；每项带上下界夹紧。
  - CLI示例（WSL bash建议）：
    - `ros2 service call /stand_walk_set_params rcl_interfaces/srv/SetParameters "parameters: [{name: 'kp', value: {type: 3, double_value: 85.0}}, {name: 'kd', value: {type: 3, double_value: 3.5}}, {name: 'gait_frequency', value: {type: 3, double_value: 0.7}}, {name: 'gait_amplitude', value: {type: 3, double_value: 0.14}}, {name: 'lift_ratio', value: {type: 3, double_value: 0.45}}, {name: 'transition_rate', value: {type: 3, double_value: 0.05}}, {name: 'ramp_time', value: {type: 3, double_value: 4.0}}, {name: 'abduction_offset_scale', value: {type: 3, double_value: 1.25}}]"`
- 话题接口：`/stand_walk_params`（类型：`std_msgs/msg/String`），格式示例：
  - `kp=85,kd=3.5,gait_frequency=0.7,gait_amplitude=0.14,lift_ratio=0.45,transition_rate=0.05,ramp_time=4.0,abduction_offset_scale=1.25`
- “超稳定”参数预设（默认用于演示直走）：
  - `kp=85, kd=3.5, gait_frequency=0.7, gait_amplitude=0.14, lift_ratio=0.45, transition_rate=0.05, ramp_time=4.0, abduction_offset_scale=1.25`

## 验证流程（交互命令）
- 构建：在WSL终端进入`ros2_ws`，运行：
  - `colcon build --symlink-install`
  - `source install/local_setup.bash`
- 显示模型：
  - `ros2 launch gaoyuxuan_display display_model.launch.py`
  - RViz中Fixed Frame若报错`map`不存在，则切换为`gaoyuxuan_jiqigou_link`或保留`map`并启用静态TF。
- 启动仿真与控制：
  - `ros2 launch pupper_mujoco_sim test_hw_interface.launch.py`
  - `python3 simple_stand_walk.py`
  - 通过服务注入“超稳定”参数（见上）或通过话题更新。
- 期望结果：
  - RViz/仿真中模型姿态稳定，控制器日志显示已切换到forward控制；机器人自动站立并平滑进入直走，无抖动或停滞。

## 交付物清单
- 新增：`ros2_ws/src/gaoyuxun_jiqigou_one_exo`（规范化ROS2包结构与安装规则）。
- 新增/更新：`gaoyuxuan_display/launch/display_model.launch.py`（含静态TF与RViz配置）。
- 已有并确认：
  - `pupperv3_mujoco_sim/launch/test_hw_interface.yaml`与`test_hw_interface.launch.py`包含`forward_kp/kd`。
  - `simple_stand_walk.py`已实现`/stand_walk_set_params`与`/stand_walk_params`并默认自动走。

## 请求确认
- 请确认是否按此计划执行编辑与构建；确认后我将：
  - 完成ROS2包规范化与安装，修复URDF潜在问题。
  - 更新显示启动与静态TF，确保RViz一次打开即可完美显示。
  - 验证Mujoco仿真，运行行走控制并注入“超稳定”参数，产出终端日志与运行说明作为成品交付。