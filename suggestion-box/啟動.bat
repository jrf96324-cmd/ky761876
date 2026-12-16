@echo off
rem Suggestion box web server - Node.js version
cd /d "%~dp0"
set ADMIN_PASSWORD=123
set PORT=8080
node server.js
pause
