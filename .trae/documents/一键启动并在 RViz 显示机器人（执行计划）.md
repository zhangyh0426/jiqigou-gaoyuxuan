## 目标
- 在 Windows+WSL 环境中一键启动并在 RViz2 中显示 Pupper V3 或 Atlas 模型，尽量避免显示连接错误。

## 前置检查（Windows）
- 确认 VcXsrv 已安装且允许通过防火墙。
- 关闭任何系统/浏览器代理（尤其是 localhost 代理），避免 WSL NAT 模式冲突。

## 一键启动（PowerShell，推荐）
- 以管理员或普通 PowerShell 运行：
  - `Set-Location 'C:\Users\simonz\Desktop\jiqi\pupperv3-monorepo-main'`
  - `powershell -NoProfile -ExecutionPolicy Bypass -File .\start_full_simulation.ps1`
- 脚本行为：
  - 自动启动/保持 X Server（`-ac -multiwindow -clipboard -nowgl`）
  - 自动解析并校验 `DISPLAY` 所用 Windows IPv4（端口 6000 探测可达）
  - 在 WSL 注入 `DISPLAY`、`QT_X11_NO_MITSHM=1`、`LIBGL_ALWAYS_INDIRECT=1`、`GDK_BACKEND=x11`，并运行 `start_robot_simulation.sh`

## 手动修复（若出现 Qt xcb 连接失败）
- 手动获取你的真实 Windows IPv4：
  - PowerShell：`(Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' -and $_.InterfaceAlias -notlike '*vEthernet*' } | Select-Object -ExpandProperty IPAddress)`
  - 从输出中选取与你本机网卡对应的地址，如 `192.168.x.y`
- 在 WSL 设置：
  - `export DISPLAY=<你的Windows_IP>:0.0`
  - `export QT_X11_NO_MITSHM=1`
  - `export LIBGL_ALWAYS_INDIRECT=1`
  - `export GDK_BACKEND=x11`
- 启动：`cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws && source /opt/ros/jazzy/setup.bash && ( [ -f install/setup.bash ] || bash build.sh ) && source install/setup.bash && ros2 launch pupper_v3_description display_model.launch.py`

## 切换 Atlas 模型（可选）
- 构建完成后启动：`ros2 launch atlas_description display_model.launch.py`
- URDF 文件位置：`ros2_ws/src/atlas_description/description/urdf/atlas_v4_with_multisense.urdf`

## 常见问题排查
- X Server 未运行：手动启动 `"C:\Program Files\VcXsrv\vcxsrv.exe" -ac -multiwindow -clipboard -nowgl`
- 显示无响应：确保防火墙允许 `vcxsrv.exe`；`Test-NetConnection -ComputerName <Windows_IP> -Port 6000` 返回可达
- `colcon` 未找到：在 WSL 运行 `sudo apt install python3-colcon-common-extensions`
- `rviz2` 未找到：运行 `sudo apt install ros-jazzy-rviz2`

## 执行与交付
- 我将按上述一键脚本流程执行，若遇到 `DISPLAY` 或 Qt 连接异常，将自动切换 IP 并重试，直到 RViz2 打开且模型显示。