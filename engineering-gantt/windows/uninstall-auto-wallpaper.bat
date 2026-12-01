@echo off
rem Remove the hourly wallpaper task.
schtasks /Delete /F /TN "EngBoardWallpaper"
pause
