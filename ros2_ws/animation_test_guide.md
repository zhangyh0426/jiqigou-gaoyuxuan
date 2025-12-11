# 动画系统测试套件使用指南

## 概述

`animation_test_suite.py` 是一个统一的动画系统测试工具，整合了所有测试功能到一个文件中。

## 功能特性

- ✅ **基础功能测试** - 测试控制器切换功能
- ✅ **实际动画测试** - 播放系统中存在的真实动画
- ✅ **自定义动画测试** - 播放指定的动画
- ✅ **完整测试套件** - 运行所有测试

## 使用方法

### 1. 运行所有测试（默认）
```bash
python3 animation_test_suite.py
```

### 2. 基础功能测试
```bash
python3 animation_test_suite.py --mode basic
```

### 3. 实际动画测试
```bash
python3 animation_test_suite.py --mode real
```

### 4. 自定义动画测试
```bash
python3 animation_test_suite.py --mode custom --animation "your_animation_name"
```

### 5. 调整等待时间
```bash
python3 animation_test_suite.py --wait-time 5.0
```

## 可用动画列表

系统中已加载的动画包括：
- `knees_recording_2025-09-04_16-15-44_0`
- `swim_recording_2025-09-04_16-10-45_0`
- `twerk_recording_2025-09-04_16-14-51_0`

## 测试流程

1. **系统初始化** - 等待ROS2系统和动画控制器准备就绪
2. **控制器切换** - 停用神经控制器，激活前向命令控制器
3. **动画播放** - 执行指定的动画序列
4. **状态恢复** - 动画完成后切换回原控制器

## 注意事项

- 确保 `animation_controller_py` 节点正在运行
- 系统提示 "No initial positions set" 是正常现象（模拟环境）
- 在实际硬件上运行效果更佳

## 预期结果

✅ 成功切换控制器
✅ 动画正常播放
✅ 系统状态正确恢复
✅ 日志显示完整的测试流程