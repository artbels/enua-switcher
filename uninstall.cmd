@echo off
rem Removes EnUa Switcher installed in this folder. See uninstall.ps1 for what it does.
copy /y "%~dp0uninstall.ps1" "%TEMP%\enuaswitcher-uninstall.ps1" >nul
powershell -NoProfile -ExecutionPolicy Bypass -Command "& ([scriptblock]::Create((Get-Content -Raw -Encoding UTF8 (Join-Path $env:TEMP 'enuaswitcher-uninstall.ps1')))) -Dir '%~dp0.' %*" & del "%TEMP%\enuaswitcher-uninstall.ps1" & pause & exit /b
