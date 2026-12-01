@echo off
rem Open the sticky-note calendar as a small window in the middle of the screen.
rem Put a shortcut to this file in shell:startup to open it at every logon.
powershell -NoProfile -WindowStyle Hidden -ExecutionPolicy Bypass -File "%~dp0open-note.ps1"
