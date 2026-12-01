@echo off
rem Open the live calendar board in an Edge app window (same browser data as the main page).
rem Put a shortcut to this file in shell:startup to open it at every logon.
set "HTML=%~dp0..\index.html"
for %%I in ("%HTML%") do set "FULL=%%~fI"
set "URL=file:///%FULL:\=/%"
start "" msedge --app="%URL%?board" --start-maximized
