@echo off
rem Install desktop and Start-menu app shortcuts (Edge app windows).
choice /C YN /M "Open the sticky-note calendar automatically at logon"
if errorlevel 2 (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-app.ps1"
) else (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-app.ps1" -Startup
)
pause
