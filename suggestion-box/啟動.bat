@echo off
chcp 65001 >nul
cd /d "%~dp0"
title 友善職場 - 建議/反映專區
rem 管理員密碼、連接埠可在此修改
set ADMIN_PASSWORD=123
set PORT=8080
node server.js
pause
