# X服务器启动指南

## 当前状态
✅ VcXsrv X服务器已启动 (版本 1.20.14.0)
✅ DISPLAY环境变量设置为 :0
✅ 学习机器狗模型已运行

## 快速启动方法

### 方法1: 使用批处理脚本 (推荐)
双击运行 `run_study_dog_model.bat` - 这个脚本会自动：
- 检查并启动X服务器
- 设置DISPLAY环境变量
- 启动学习机器狗模型

### 方法2: 手动启动
1. **启动X服务器**:
   ```powershell
   Start-Process -FilePath "C:\Program Files\VcXsrv\vcxsrv.exe" -ArgumentList ":0 -multiwindow -clipboard -wgl -ac"
   ```

2. **启动模型**:
   ```bash
   # 在WSL中运行
   cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws
   source install/setup.bash
   ros2 launch study_dog_description display_model.launch.py
   ```

## 故障排除

### 如果看不到窗口
1. **检查任务栏**: 寻找VcXsrv图标
2. **检查Windows防火墙**: 确保允许VcXsrv通过
3. **重启X服务器**: 
   ```powershell
   Stop-Process -Name vcxsrv -Force
   Start-Process -FilePath "C:\Program Files\VcXsrv\vcxsrv.exe" -ArgumentList ":0 -multiwindow -clipboard -wgl -ac"
   ```

### 常用命令
- **查看X服务器进程**: `Get-Process | Where-Object {$_.ProcessName -like "*vcxsrv*"}`
- **停止X服务器**: `Stop-Process -Name vcxsrv -Force`

## 窗口说明
启动后会看到两个窗口：
1. **RViz2**: 显示机器狗3D模型的主界面
2. **Joint State Publisher GUI**: 关节控制面板，用于调整机器人姿态

## 注意事项
- 首次启动可能需要几秒钟加载时间
- 确保防火墙允许VcXsrv网络访问
- 如果窗口最小化，检查Windows任务栏