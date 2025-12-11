Write-Host "=== Study Dog Model Test Script ===" -ForegroundColor Cyan

# Check if study dog model files exist
Write-Host "\n=== Checking Model Files ===" -ForegroundColor Green
try {
    # Check URDF file
    $urdfPath = "c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/study_dog_description/description/urdf/study_dog.urdf"
    if (Test-Path $urdfPath) {
        Write-Host "✅ URDF model file exists: $urdfPath" -ForegroundColor Green
        
        # Check URDF content
        $urdfContent = Get-Content -Path $urdfPath -Raw
        if ($urdfContent -match '<robot name="study_dog"') {
            Write-Host "✅ Robot name correctly set to 'study_dog'" -ForegroundColor Green
        } else {
            Write-Host "❌ Robot name not correctly set" -ForegroundColor Red
        }
    } else {
        Write-Host "❌ URDF model file does not exist: $urdfPath" -ForegroundColor Red
    }
    
    # Check meshes directory and files
    $meshesDir = "c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/study_dog_description/description/meshes"
    if (Test-Path $meshesDir -PathType Container) {
        $meshFiles = Get-ChildItem -Path $meshesDir -Filter "*.STL" | Measure-Object
        Write-Host "✅ Meshes directory exists, contains $($meshFiles.Count) STL files" -ForegroundColor Green
    } else {
        Write-Host "❌ Meshes directory does not exist: $meshesDir" -ForegroundColor Red
    }
    
    # Check launch file
    $launchFile = "c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/study_dog_description/launch/display_model.launch.py"
    if (Test-Path $launchFile) {
        Write-Host "✅ Launch file exists: $launchFile" -ForegroundColor Green
    } else {
        Write-Host "❌ Launch file does not exist: $launchFile" -ForegroundColor Red
    }
    
    # Check package.xml
    $packageXml = "c:/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws/src/study_dog_description/package.xml"
    if (Test-Path $packageXml) {
        Write-Host "✅ Package.xml exists: $packageXml" -ForegroundColor Green
    } else {
        Write-Host "❌ Package.xml does not exist: $packageXml" -ForegroundColor Red
    }
    
    Write-Host "\n=== Launch Instructions ===" -ForegroundColor Cyan
    Write-Host "To launch the study dog model, follow these steps:"
    Write-Host "1. Make sure WSL is installed and has ROS2 configured"
    Write-Host "2. Ensure X Server (VcXsrv) is installed and running"
    Write-Host "3. Execute these commands in WSL terminal:"
    Write-Host "   cd /mnt/c/Users/simonz/Desktop/jiqi/pupperv3-monorepo-main/ros2_ws"
    Write-Host "   source install/setup.bash"
    Write-Host "   colcon build --packages-select study_dog_description"
    Write-Host "   source install/setup.bash"
    Write-Host "   ros2 launch study_dog_description display_model.launch.py"
    Write-Host ""
    Write-Host "Alternatively, you can run our created batch script:"
    Write-Host "run_study_dog_model.bat"
    
} catch {
    Write-Host "Error: $_" -ForegroundColor Red
    Write-Host "Please check file paths and permissions."
}