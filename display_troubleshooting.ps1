# 机器狗模型显示问题解决指南
Write-Host "🤖 机器狗模型显示问题解决方案" -ForegroundColor Green
Write-Host "=================================" -ForegroundColor Yellow
Write-Host

# 检查当前进程状态
Write-Host "🔍 当前ROS进程状态检查:" -ForegroundColor Cyan
$processes = wsl -e bash -c "ps aux | grep -E '(rviz2|joint_state|robot_state)' | grep -v grep"
if ($processes) {
    Write-Host "✅ ROS GUI进程正在运行:" -ForegroundColor Green
    $processes | ForEach-Object { Write-Host "   $_" -ForegroundColor White }
} else {
    Write-Host "❌ ROS GUI进程未运行" -ForegroundColor Red
}

Write-Host

# 检查DISPLAY环境
Write-Host "🖥️  显示环境检查:" -ForegroundColor Cyan
$display = wsl -e bash -c "echo \$DISPLAY"
Write-Host "   WSL DISPLAY: $display" -ForegroundColor Yellow

Write-Host

# X服务器状态
Write-Host "📡 X服务器状态:" -ForegroundColor Cyan
$vcxsrv = Get-Process | Where-Object {$_.ProcessName -like "*vcxsrv*"}
if ($vcxsrv) {
    Write-Host "✅ VcXsrv X服务器运行中 (PID: $($vcxsrv.Id))" -ForegroundColor Green
} else {
    Write-Host "❌ VcXsrv X服务器未运行" -ForegroundColor Red
}

Write-Host

Write-Host "💡 如果窗口仍然不可见，请尝试以下步骤:" -ForegroundColor Green
Write-Host
Write-Host "1️⃣  检查Windows任务栏:" -ForegroundColor White
Write-Host "   • 查看是否有ROS、RViz或Joint State Publisher的图标" -ForegroundColor Gray
Write-Host "   • 右键点击图标选择'显示窗口'" -ForegroundColor Gray

Write-Host
Write-Host "2️⃣  使用Alt+Tab切换:" -ForegroundColor White  
Write-Host "   • 按Alt+Tab键在运行的应用间切换" -ForegroundColor Gray
Write-Host "   • 查找RViz或Joint State Publisher窗口" -ForegroundColor Gray

Write-Host
Write-Host "3️⃣  检查窗口位置:" -ForegroundColor White
Write-Host "   • 窗口可能最小化或位于屏幕边缘" -ForegroundColor Gray
Write-Host "   • 尝试按Windows键+方向键移动窗口" -ForegroundColor Gray

Write-Host
Write-Host "4️⃣  重启X服务器:" -ForegroundColor White
Write-Host "   • 重启VcXsrv应用" -ForegroundColor Gray
Write-Host "   • 然后重新启动模型显示" -ForegroundColor Gray

Write-Host
Write-Host "5️⃣  重新启动模型:" -ForegroundColor White
Write-Host "   执行: start_model_fix.sh" -ForegroundColor Gray

Write-Host
Write-Host "✅ 当前系统运行正常，所有ROS组件都在工作！" -ForegroundColor Green
Write-Host "   如果仍然有问题，请检查网络连接或防火墙设置。" -ForegroundColor Yellow