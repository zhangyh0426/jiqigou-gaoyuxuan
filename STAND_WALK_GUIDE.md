# 机器狗站立行走控制使用说明
# Pupper Robot Stand and Walk Control Guide

## 🎯 功能概述 (Overview)

本项目提供了最简单的机器狗站立和行走控制方案，包含以下功能：
- ✅ **站立控制** - 让机器狗从坐姿站立起来
- ✅ **坐下控制** - 让机器狗安全地坐下
- ✅ **行走控制** - 实现基础的对角步态行走
- ✅ **交互界面** - 简单易用的命令行控制

## 🚀 快速开始 (Quick Start)

### 1. 环境准备 (Environment Setup)

确保ROS2环境已正确设置：
```bash
# 检查ROS2环境
echo $ROS_DISTRO

# 如果未设置，请source ROS2环境
source /opt/ros/humble/setup.bash
```

### 2. 启动控制系统 (Start Control System)

#### 方法1：自动启动 (推荐)
```bash
# 给启动脚本添加执行权限
chmod +x launch_stand_walk.sh

# 运行启动脚本
./launch_stand_walk.sh
```

#### 方法2：手动启动
```bash
# 1. 启动控制器管理器
ros2 run controller_manager spawner forward_position_controller
ros2 run controller_manager spawner forward_kp_controller  
ros2 run controller_manager spawner forward_kd_controller

# 2. 启动站立行走控制器
python3 simple_stand_walk.py

# 3. 在新终端中启动命令发布器
python3 pupper_command_publisher.py
```

### 3. 控制命令 (Control Commands)

启动命令发布器后，输入以下命令：

```
stand  # 站立
sit    # 坐下
walk   # 开始行走
stop   # 停止行走
help   # 显示帮助
demo   # 运行演示序列
quit   # 退出程序
```

## 📋 测试功能 (Testing)

### 自动测试
```bash
# 运行自动化测试脚本
python3 test_stand_walk.py
```

测试将自动执行以下序列：
1. 站立 (4秒)
2. 行走 (6秒) 
3. 停止 (2秒)
4. 坐下 (4秒)
5. 站立 (3秒)
6. 行走 (5秒)
7. 停止 (2秒)
8. 坐下 (3秒)

### 手动测试
1. 观察机器狗是否能平稳站立
2. 检查行走时步态是否协调
3. 验证坐下动作是否安全

## ⚙️ 参数调节 (Parameter Tuning)

### 控制参数 (Control Parameters)
在`simple_stand_walk.py`中可调整：

```python
# 控制增益 (Control Gains)
kp = 5.0  # 位置控制增益 (Position Control Gain)
kd = 0.25  # 阻尼控制增益 (Damping Control Gain)

# 步态参数 (Gait Parameters)
gait_frequency = 1.0  # 步态频率 [Hz]
gait_amplitude = 0.2  # 步态幅度 [rad]
```

### 姿态调节 (Pose Adjustment)
```python
# 站立姿态 (Standing Pose)
standing_pose = np.array([
    0.26, 0.0, -0.52,   # 右前腿
    -0.26, 0.0, 0.52,   # 左前腿
    0.26, 0.0, -0.52,   # 右后腿  
    -0.26, 0.0, 0.52    # 左后腿
])
```

## 🔧 故障排除 (Troubleshooting)

### 常见问题 (Common Issues)

#### 1. 控制器无法启动
```bash
# 检查ROS2环境
ros2 topic list

# 检查控制器状态
ros2 service call /controller_manager/list_controllers
```

#### 2. 机器狗无法站立
- 检查电机是否上电
- 确认关节限位设置正确
- 调整KP增益参数

#### 3. 行走不稳定
- 降低步态频率
- 减小步态幅度
- 检查地面摩擦力

#### 4. 关节抖动
- 增加KD阻尼参数
- 降低KP增益
- 检查电机编码器

### 安全注意事项 (Safety Notes)

⚠️ **重要安全提示：**
1. **首次测试时请将机器狗放在安全位置**
2. **保持与机器狗的安全距离**
3. **准备急停开关**
4. **确保测试区域无障碍物**
5. **从低增益参数开始调试**

## 📊 数据记录 (Data Logging)

测试数据将自动保存为：
```
test_data_YYYYMMDD_HHMMSS.txt
```

包含：
- 关节位置数据
- 命令历史记录
- 运动范围分析
- 性能统计数据

## 🎓 学习建议 (Learning Tips)

### 理解步态控制原理
1. **对角步态**：对角线腿同时运动
2. **相位控制**：前后腿相位差180°
3. **平衡控制**：通过重心调节保持稳定

### 进阶改进方向
1. 添加IMU反馈控制
2. 实现更复杂的步态
3. 增加速度调节功能
4. 添加障碍物避让

## 📞 支持与反馈 (Support & Feedback)

如遇到问题，请：
1. 检查ROS2日志：`ros2 log list`
2. 查看节点状态：`ros2 node list`
3. 监控话题数据：`ros2 topic echo /joint_states`

---

**祝使用愉快！希望您的机器狗能够顺利站立和行走！** 🐕