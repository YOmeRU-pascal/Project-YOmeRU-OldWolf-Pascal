@echo off
setlocal
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0rx580\GTA6_Launcher_UI.ps1" %*
endlocal
