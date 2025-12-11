## 问题确认
- RViz未显示：当前将URDF中的网格路径替换为 `file:///C:/...`，WSL环境下应改为 `/mnt/c/...` 或 `file:///mnt/c/...`，导致资源解析失败。
- 仿真仍为旧模型：`pupper_mujoco_sim`使用 `pupper_v3_description/description/pupper_v3_mujoco.urdf.xacro`（包含旧URDF与ros2_control配置）。需要切换到高玉轩模型资源。

## 解决方案
### 1) 修复RViz显示（最快）
- 修改 `gaoyuxuan_display/launch/display_model.launch.py` 的替换逻辑：将 `package://gaoyuxun_jiqigou_one_exo/meshes/` 替换为 `/mnt/c/Users/.../meshes/`（或 `file:///mnt/c/...`），确保WSL路径可读。
- 移除或更换RViz配置文件参数，避免无效路径导致RViz报错；保留静态TF `map->gaoyuxuan_jiqigou_link`。
- 验证：启动显示launch，确认Robot已初始化，网格正常渲染。

### 2) 切换仿真环境模型（安全且可控）
- 目标：在不破坏现有控制器与Mujoco插件的前提下，替换仿真显示用几何网格到高玉轩模型资源，使仿真窗口显示为新外观。
- 做法：
  - 更新 `pupper_v3_description/description/urdf/pupper_v3.edited.fixed.urdf` 中的 `<visual><mesh filename=...>` 路径，逐步替换为 `C:/Users/.../ceshi_gaoyuxuan_jiqigou_one/.../meshes/*.STL`（WSL路径格式）。
  - 保留原关节/链接命名与 `pupper_v3_mujoco.ros2_control.xacro`，确保 `controller_manager` 和 `mujoco_hardware_interface` 仍能工作。
  - 优先替换机身（body）与大腿/小腿外观的网格，若某些新网格与旧链接坐标不完全匹配，先以机身+主要肢体显示为准；后续可迭代精细配准。
- 验证：重新 `ros2 launch pupper_mujoco_sim test_hw_interface.launch.py`，确认Forward控制器仍激活，仿真窗口显示新外观并保持行走。

### 3) 备选方案（较大改动，必要时执行）
- 新建 `gaoyuxuan_mujoco.urdf.xacro`：包含高玉轩URDF并添加 `ros2_control` 区块，匹配12个关节命名；替换 `test_hw_interface.launch.py` 的 `robot_description` 来源。
- 由于高玉轩URDF关节名与当前控制脚本/控制器不一致，此路径涉及较多映射工作，作为后续迭代。

## 交付与验证
- 更新显示launch并修复WSL路径，RViz正常显示。
- 更新旧URDF网格到新模型资源，仿真窗口显示为高玉轩外观；控制脚本 `simple_stand_walk.py` 保持可行走。
- 终端验证：
  - `ros2 topic info /forward_*_controller/commands` 发布/订阅仍为1。
  - 控制器日志显示激活；行走平滑无抖动。

## 风险与说明
- 直接用高玉轩URDF替换仿真描述会缺失 `ros2_control` 配置，导致控制器无法工作；因此先替换渲染网格，保留控制结构。
- 若需要完全以高玉轩关节体系运行仿真，将进入备选方案的映射与xacro集成。

## 确认
- 请确认按此方案执行：先修复RViz路径显示，再在仿真URDF中替换网格以呈现高玉轩外观，保持控制器与行走稳定。确认后我将立即实施、验证并给出终端与窗口截图说明。