## 目标
- 使用 Windows 的 VcXsrv 作为 X Server，明确设置 WSL 中的 `DISPLAY=<Windows_IP>:0.0`，在 RViz2 中显示 Pupper/Atlas 机器人。

## 步骤（Windows）
- 启动 X Server：
  - 双击运行：`"C:\Program Files\VcXsrv\vcxsrv.exe" -ac -multiwindow -clipboard -nowgl`
  - 防火墙允许 `vcxsrv.exe` 访问网络
- 获取 Windows IPv4（任选其一）：
  - PowerShell：`(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' -and $_.InterfaceAlias -notlike '*vEthernet*' } | Select-Object -ExpandProperty IPAddress)`
  - 或 `ipconfig` 中对应网卡的 IPv4 地址（如 `192.168.x.y`）

## 步骤（WSL）
- 设置显示与环境变量：
  - `export DISPLAY=<Windows_IP>:0.0`
  - `export QT_X11_NO_MITSHM=1`
  - `export LIBGL_ALWAYS_INDIRECT=1`
  - `export GDK_BACKEND=x11`
- 启动仿真：
  - `cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws`
  - `source /opt/ros/jazzy/setup.bash`
  - `([ -f install/setup.bash ] || bash build.sh)`
  - `source install/setup.bash`
  - `ros2 launch pupper_v3_description display_model.launch.py`

## Atlas（可选）
- 构建完成后：`ros2 launch atlas_description display_model.launch.py`
- URDF：`ros2_ws/src/atlas_description/description/urdf/atlas_v4_with_multisense.urdf`

## 验证与排查
- 端口连通：`Test-NetConnection <Windows_IP> -Port 6000`（PowerShell）应可达
- 若 `qt.qpa.xcb` 仍报错：确认 `DISPLAY` 主机不是空或异常地址；继续保持上述环境变量；确保 `vcxsrv.exe` 未被防火墙阻止

## 我将执行
- 依次完成：启动 X Server → 解析并设置 `DISPLAY` → 注入 Qt/X11 环境变量 → 构建/加载 ROS2 工作区 → 启动 RViz2 显示机器人。若失败，将自动调整 IP 并重试，直到在软件中显示出机器人。