# X服务器安装和配置指南

## 手动安装VcXsrv

由于自动安装过程中遇到问题，请按照以下步骤手动安装VcXsrv：

1. 打开浏览器，访问VcXsrv官方下载页面：[https://sourceforge.net/projects/vcxsrv/](https://sourceforge.net/projects/vcxsrv/)
2. 点击「Download」按钮下载最新版本
3. 下载完成后，运行安装程序
4. 在安装向导中，使用默认设置完成安装

## 配置WSL环境

以下脚本已经配置好了WSL的DISPLAY环境变量：

```bash
# 检查bashrc配置
bash -c "cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main && bash configure_wsl.sh"
```

## 启动X服务器和机器人模拟

### 方法一：使用集成脚本（推荐）

1. 先确保VcXsrv已手动安装完成
2. 双击运行 `run_robot_simulation_simple.bat`

### 方法二：手动启动（详细步骤）

1. 启动X服务器：
   - 方法A：打开开始菜单，搜索并运行「XLaunch」
   - 方法B：运行安装目录中的vcxsrv.exe，使用 `-ac -nowgl -multiwindow` 参数

2. 运行机器人模拟：
   - 双击运行 `run_robot_simulation_manual.bat`

## 故障排除

如果遇到图形界面问题：

1. 确认VcXsrv正在运行（查看任务管理器中的vcxsrv.exe进程）
2. 检查Windows防火墙是否允许VcXsrv访问网络
3. 确保WSL的DISPLAY环境变量正确设置

## 快捷启动文件

项目中已包含以下快捷启动文件：

- `run_robot_simulation_simple.bat` - 简化版启动脚本
- `run_robot_simulation_manual.bat` - 假设X服务器已启动的脚本
- `start_xserver_simple.bat` - 仅启动X服务器的脚本