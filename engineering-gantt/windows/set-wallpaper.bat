@echo off
rem Set the newest board PNG in Downloads as the desktop wallpaper.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0set-wallpaper.ps1"
pause
