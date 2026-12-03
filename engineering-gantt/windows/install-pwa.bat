@echo off
rem Serve the app on http://localhost:8765 so Edge can install it as a PWA. Close this window when done.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0install-pwa.ps1"
