@echo off
rem Suggestion box web server - Windows built-in PowerShell, no install needed
rem Admin password and port can be changed below
cd /d "%~dp0"
set ADMIN_PASSWORD=123
set PORT=8080
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
pause
