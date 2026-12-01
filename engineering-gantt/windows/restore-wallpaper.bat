@echo off
rem Restore your original wallpaper (saved the first time set-wallpaper ran).
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0set-wallpaper.ps1" -Restore
pause
