## 目标与验收标准
- 完整替换现有“原始模型”，用 `/ceshi_gaoyuxuan_jiqigou_one/gaoyuxun_jiqigou_one_exo` 的最新模型。
- 验收标准：
  1) RViz 能正确显示模型（材质/坐标系/关节树无报错）；
  2) ros2_control 控制链路可用，Forward 位置/KP/KD 控制器正常启动；
  3) 控制脚本能让机器人从站立到稳定行走，且服务接口可实时调参；
  4) 仿真/展示启动流程顺畅无异常日志（overrun 可接受但不影响动作）。

## 现状评估（只读）
- 现用模型包：`pupper_v3_description`，在 `test_hw_interface.launch.py` 中通过 FindPackageShare 引用其 `pupper_v3_mujoco.urdf.xacro`（ros2_ws/src/pupperv3_mujoco_sim/launch/test_hw_interface.launch.py:33–36）。
- 新模型目录：`/c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ceshi_gaoyuxuan_jiqigou_one/` 同时存在两个结构：
  - `gaoyuxun_jiqigou_one_exo/`（含 urdf、meshes、package.xml、launch/display/gazebo）
  - `ros2_wx_gaoyuxuan_jiqigou_one_exo/src/...`（镜像结构）
- 新模型未提供 ros2_control xacro（命令接口、系统插件），需要补齐以打通控制链路。

## 替换方案
### 1. 引入并标准化新模型包
- 将 `gaoyuxun_jiqigou_one_exo/` 作为新的 description 包加入 `ros2_ws/src`（保留其原有 package.xml 与 CMakeLists.txt，如缺失则最小化补齐安装规则）。
- 统一使用该包的 `urdf/gaoyuxun_jiqigou_one_exo.urdf` 作为主模型源。

### 2. 增加 ros2_control 定义（xacro）
- 在新包 `description/` 下新增：
  - `gaoyuxun_jiqigou_one_exo.ros2_control.xacro`：定义 `ros2_control` system 与硬件/仿真接口参数（沿用当前 Mujoco 硬件接口参数风格），为每个关节声明 `command_interface: position/kp/kd` 与 `state_interface`。
  - `gaoyuxun_jiqigou_one_exo.urdf.xacro`：包裹原始 URDF 并 `<xacro:include>` 上述 ros2_control xacro；对外导出 `<xacro:gaoyuxun_system/>`。
- 依据提供的 `config/joint_names_gaoyuxun_jiqigou_one_exo.yaml` 枚举关节名以生成 Forward 控制器的 joints 列表。

### 3. 更新控制器与启动流程
- 修改 `pupperv3_mujoco_sim/launch/test_hw_interface.launch.py`：
  - 将 FindPackageShare 指向新包 `gaoyuxun_jiqigou_one_exo`，URDF 路径改为新 xacro。
  - 保持现有 `joint_state_broadcaster`→并行 spawn 三个 forward 控制器（位置/KP/KD）。
- 修改 `pupperv3_mujoco_sim/launch/test_hw_interface.yaml`：
  - 将 joints 列表替换为新模型的关节名；继续使用 `interface_name: position/kp/kd`。

### 4. 更新展示与TF链路
- 新增/更新 RViz 启动：
  - `display_model.launch.py` 指向新包 URDF；固定坐标系（例如 `base_link`/`pigu_link`）与相机视角配置。
  - 若需要静态 TF（如 `map→odom→base_link` 或 `base_link→pigu_link`），复用现有静态 TF 发布器。

### 5. 保持控制脚本与服务接口兼容
- 继续使用已改造的控制脚本 `simple_stand_walk.py`：
  - 话题：`/forward_position_controller/commands`、`/forward_kp_controller/commands`、`/forward_kd_controller/commands`
  - 服务：`/stand_walk_set_params`（`rcl_interfaces/srv/SetParameters`）更新 `kp/kd` 与步态参数（已实现）。
- 如关节数量或命名发生变化，调整脚本的目标姿态数组与索引映射，以适配新 URDF 的关节拓扑。

### 6. 清理旧模型（安全替换）
- 为保证仓库内其他模块不受破坏，采取“软删除/替换引用”策略：
  - 将所有引用从 `pupper_v3_description` 切换到 `gaoyuxun_jiqigou_one_exo`。
  - 若无其他包依赖，移除 `pupper_v3_description` 在工作区的参与构建（从 `src` 移出或归档到 `archive/`）。

## 验证步骤
1. 构建：`colcon build --symlink-install`，确认无 xacro/URDF/依赖错误。
2. 展示：`ros2 launch <new_package> display_model.launch.py`，RViz 正常显示模型与TF。
3. 控制器：`ros2 launch pupper_mujoco_sim test_hw_interface.launch.py`，观察三类 forward 控制器成功激活。
4. 动作：运行 `python3 simple_stand_walk.py`，机器人站立并开始稳定直走。
5. 调参：调用 `/stand_walk_set_params` 服务批量更新参数（如 `kp=85,kd=3.5,...`），确认日志“服务参数更新”与动作稳定性提升。

## 风险与兼容性注意
- 新模型若缺失惯性/碰撞或坐标系定义不合理，会影响 RViz 显示与控制稳定性；将逐项校验并补齐。
- 关节命名与数量变化需同步更新控制器 joints 与脚本索引；否则会出现命令数组长度不匹配或动作异常。
- 若保留 Mujoco 仿真，需确保新模型具备仿真 XML 或沿用现有接口参数；否则仅提供 RViz 展示与 ros2_control 驱动。

## 交付物
- 新模型包集成（URDF + ros2_control xacro + RViz 启动）。
- 更新后的控制器 YAML 与 launch 文件。
- 流程文档：展示、控制器、脚本、服务的启动与验证说明。

请确认上述替换方案；得到确认后，我将开始实施（编辑包、xacro、launch、YAML、脚本索引映射），并在本地完整验证“显示完美 + 流程顺畅”后再交付。