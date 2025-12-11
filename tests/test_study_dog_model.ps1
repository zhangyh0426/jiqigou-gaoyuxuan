Write-Host "=== 学习机器狗模型测试脚本 ===" -ForegroundColor Cyan

# 检查学习机器狗模型文件是否存在
Write-Host "\n=== 检查模型文件 ===" -ForegroundColor Green
try {
    # 检查URDF文件
    $urdfPath = "c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/study_dog_description/description/urdf/study_dog.urdf"
    if (Test-Path $urdfPath) {
        Write-Host "✅ URDF模型文件存在: $urdfPath" -ForegroundColor Green
        
        # 检查URDF文件内容
        $urdfContent = Get-Content -Path $urdfPath -Raw
        if ($urdfContent -match '<robot name="study_dog"') {
            Write-Host "✅ 机器人名称已正确设置为 'study_dog'" -ForegroundColor Green
        } else {
            Write-Host "❌ 机器人名称未正确设置" -ForegroundColor Red
        }
    } else {
        Write-Host "❌ URDF模型文件不存在: $urdfPath" -ForegroundColor Red
    }
    
    # 检查meshes目录和文件
    $meshesDir = "c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/study_dog_description/description/meshes"
    if (Test-Path $meshesDir -PathType Container) {
        $meshFiles = Get-ChildItem -Path $meshesDir -Filter "*.STL" | Measure-Object
        Write-Host "✅ Meshes目录存在，包含 $($meshFiles.Count) 个STL文件" -ForegroundColor Green
    } else {
        Write-Host "❌ Meshes目录不存在: $meshesDir" -ForegroundColor Red
    }
    
    # 检查launch文件
    $launchFile = "c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/study_dog_description/launch/display_model.launch.py"
    if (Test-Path $launchFile) {
        Write-Host "✅ Launch文件存在: $launchFile" -ForegroundColor Green
    } else {
        Write-Host "❌ Launch文件不存在: $launchFile" -ForegroundColor Red
    }
    
    # 检查package.xml
    $packageXml = "c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/study_dog_description/package.xml"
    if (Test-Path $packageXml) {
        Write-Host "✅ Package.xml存在: $packageXml" -ForegroundColor Green
    } else {
        Write-Host "❌ Package.xml不存在: $packageXml" -ForegroundColor Red
    }
    
    Write-Host "\n=== 启动说明 ===" -ForegroundColor Cyan
    Write-Host "要启动学习机器狗模型，请按照以下步骤操作："
    Write-Host "1. 确保WSL已安装并配置了ROS2环境"
    Write-Host "2. 确保X服务器（VcXsrv）已安装并正在运行"
    Write-Host "3. 在WSL终端中执行以下命令："
    Write-Host "   cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws"
    Write-Host "   source install/setup.bash"
    Write-Host "   colcon build --packages-select study_dog_description"
    Write-Host "   source install/setup.bash"
    Write-Host "   ros2 launch study_dog_description display_model.launch.py"
    Write-Host ""
    Write-Host "或者，您可以直接运行我们创建的批处理脚本："
    Write-Host "run_study_dog_model.bat"
    
} catch {
    Write-Host "执行错误: $_" -ForegroundColor Red
    Write-Host "请检查文件路径和权限设置。"
}