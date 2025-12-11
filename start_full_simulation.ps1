Param()

$ErrorActionPreference = 'Stop'
Write-Host "=================================================="
Write-Host "          ONE-CLICK ROBOT SIMULATION"
Write-Host "=================================================="

# Check X Server
$vcxsrv = "C:\Program Files\VcXsrv\vcxsrv.exe"
if (-not (Test-Path $vcxsrv)) {
  Write-Host "ERROR: VcXsrv X Server not found!" -ForegroundColor Red
  Write-Host "Please install VcXsrv. See X_SERVER_SETUP_GUIDE.md"
  exit 1
}

# Start X Server if not running
$xRunning = Get-Process -ErrorAction SilentlyContinue | Where-Object { $_.Name -eq 'vcxsrv' }
if ($xRunning) {
  Write-Host "X Server is already running."
} else {
  Write-Host "Starting X Server..."
  Start-Process -FilePath $vcxsrv -ArgumentList "-ac","-multiwindow","-clipboard","-nowgl" | Out-Null
  Start-Sleep -Seconds 2
}

# Resolve Windows host IP for DISPLAY
$ip = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' -and $_.InterfaceAlias -notlike '*vEthernet*' } | Select-Object -ExpandProperty IPAddress | Select-Object -First 1)
if (-not $ip) {
  Write-Host "WARNING: Could not resolve Windows IPv4 address automatically." -ForegroundColor Yellow
  Write-Host "Falling back to WSL nameserver..."
  $ip = wsl bash -lc "grep -m1 -oP '(?<=nameserver )[\d.]+' /etc/resolv.conf"
}
Write-Host "Using DISPLAY IP: $ip"

# Connectivity probe for X11 (port 6000). Try alternate candidates if unreachable.
try {
  $ok = (Test-NetConnection -ComputerName $ip -Port 6000 -InformationLevel Quiet)
} catch { $ok = $false }
if (-not $ok) {
  Write-Host "X11 port 6000 not reachable on $ip, scanning local IPv4 candidates..." -ForegroundColor Yellow
  $candidates = Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '127.*' -and $_.IPAddress -notlike '169.254.*' } | Select-Object -ExpandProperty IPAddress
  foreach ($c in $candidates) {
    try { $ok2 = (Test-NetConnection -ComputerName $c -Port 6000 -InformationLevel Quiet) } catch { $ok2 = $false }
    if ($ok2) { $ip = $c; Write-Host "Switching DISPLAY IP to reachable: $ip"; break }
  }
  if (-not $ok2) {
    Write-Host "Fallback to WSL default gateway..." -ForegroundColor Yellow
    $gw = wsl bash -lc "ip route | awk '/default/ {print $3}'"
    if ($gw) { $ip = $gw; Write-Host "Using gateway DISPLAY IP: $ip" }
  }
}

# Run WSL simulation with environment
$repoPath = "'/mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main'"
$cmd = "export DISPLAY=$ip:0.0; export QT_X11_NO_MITSHM=1; export LIBGL_ALWAYS_INDIRECT=1; export GDK_BACKEND=x11; unset http_proxy https_proxy HTTP_PROXY HTTPS_PROXY; cd $repoPath; echo Environment check: DISPLAY=`$DISPLAY; bash start_robot_simulation.sh"
Write-Host "Starting simulation in WSL..."
wsl bash -lc $cmd

