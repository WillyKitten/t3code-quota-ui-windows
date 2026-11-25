@echo off
powershell.exe -NoProfile -ExecutionPolicy Bypass -File "%~dp0Beta.ps1" -Action Restore
pause
