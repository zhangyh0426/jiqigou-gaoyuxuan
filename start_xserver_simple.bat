@echo off

echo Starting X Server for WSL graphics...
"C:\Program Files\VcXsrv\vcxsrv.exe" -ac -nowgl -multiwindow

echo X Server started.