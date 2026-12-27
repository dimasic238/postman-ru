@echo off
powershell.exe -NoProfile -ExecutionPolicy RemoteSigned -File "%~dp0patch.ps1" -Restore
pause
