@echo off
rem Remove the app shortcuts (your data in Edge is kept).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-app.ps1" -Uninstall
pause
