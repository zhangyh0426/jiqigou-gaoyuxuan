# Simple PowerShell script to directly download and install VcXsrv

Write-Host "===== Direct VcXsrv Installation ====="

# Define paths
$vcxsrvInstaller = "$env:TEMP\vcxsrv-setup.exe"
$vcxsrvPath = "C:\Program Files\VcXsrv\vcxsrv.exe"

if (Test-Path -Path $vcxsrvPath) {
    Write-Host "VcXsrv is already installed at: $vcxsrvPath"
} else {
    Write-Host "Downloading VcXsrv installer..."
    try {
        # Direct download link for VcXsrv
        $downloadUrl = "https://downloads.sourceforge.net/project/vcxsrv/vcxsrv/1.20.14.0/vcxsrv-64.1.20.14.0.installer.exe"
        
        # Download the installer
        Invoke-WebRequest -Uri $downloadUrl -OutFile $vcxsrvInstaller -UseBasicParsing
        Write-Host "Download completed: $vcxsrvInstaller"
        
        # Install VcXsrv silently
        Write-Host "Installing VcXsrv..."
        Start-Process -FilePath $vcxsrvInstaller -ArgumentList "/S" -Wait -NoNewWindow
        
        # Verify installation
        if (Test-Path -Path $vcxsrvPath) {
            Write-Host "VcXsrv installed successfully!"
        } else {
            Write-Host "ERROR: VcXsrv installation failed!"
        }
    } catch {
        Write-Host "Installation error: $_"
        Write-Host "Please manually download and install VcXsrv from: https://sourceforge.net/projects/vcxsrv/"
    }
}

Write-Host "\nPress any key to exit..."
Read-Host