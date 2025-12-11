# 机器狗GUI窗口快速修复工具
# Robot Dog GUI Window Quick Fix Tool

Write-Host "🤖 机器狗GUI窗口修复工具" -ForegroundColor Green
Write-Host "=========================" -ForegroundColor Yellow
Write-Host

# 检查进程状态
Write-Host "🔍 检查GUI进程状态..." -ForegroundColor Cyan
$rosProcesses = wsl -e bash -c "ps aux | grep -E '(rviz2|joint_state)' | grep -v grep"

if ($rosProcesses) {
    Write-Host "✅ ROS GUI进程正在运行:" -ForegroundColor Green
    $rosProcesses | ForEach-Object { Write-Host "   $_" -ForegroundColor White }
} else {
    Write-Host "❌ ROS GUI进程未运行" -ForegroundColor Red
    Write-Host "需要启动模型..." -ForegroundColor Yellow
}

Write-Host

# 检查DISPLAY设置
Write-Host "🖥️  检查DISPLAY环境..." -ForegroundColor Cyan
$display = wsl -e bash -c "echo \$DISPLAY"
Write-Host "   WSL DISPLAY: $display" -ForegroundColor Yellow

Write-Host

# 提供解决方案
Write-Host "💡 如果窗口不可见，请尝试:" -ForegroundColor Green
Write-Host "1. 📋 检查Windows任务栏中的ROS应用图标" -ForegroundColor White
Write-Host "2. ⌨️  按Alt+Tab切换到ROS应用窗口" -ForegroundColor White
Write-Host "3. 🖱️  右键点击任务栏图标，选择'显示窗口'" -ForegroundColor White
Write-Host "4. 📐 检查窗口是否在屏幕边缘或被其他窗口遮挡" -ForegroundColor White
Write-Host "5. 🔄 重启X服务器: 重启VcXsrv" -ForegroundColor White
Write-Host "6. 🚀 重启模型: 使用 start_model_fix.sh" -ForegroundColor White

Write-Host
Write-Host "🔧 进程状态详情:" -ForegroundColor Cyan
wsl -e bash -c "ps aux | grep -E '(rviz2|joint_state|robot_state)' | grep -v grep | awk '{print "" \$2 \" \" \$11 \" \" \$12 \" \" \$13}'"

Write-Host
Write-Host "✅ 诊断完成!" -ForegroundColor Green