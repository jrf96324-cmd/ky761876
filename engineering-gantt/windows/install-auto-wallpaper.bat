@echo off
rem Register a scheduled task that refreshes the wallpaper every hour (current user, no admin needed).
set "PS1=%~dp0set-wallpaper.ps1"
schtasks /Create /F /SC HOURLY /MO 1 /TN "EngBoardWallpaper" /TR "powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File \"%PS1%\""
if errorlevel 1 (
  echo.
  echo Failed to create the scheduled task.
) else (
  echo.
  echo OK: task "EngBoardWallpaper" will update the wallpaper every hour.
  powershell -NoProfile -ExecutionPolicy Bypass -File "%PS1%"
)
pause
