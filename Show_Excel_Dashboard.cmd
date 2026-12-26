@echo off
cd /d "%~dp0"
powershell.exe -NoProfile -File "scripts\show_excel_dashboard.ps1"
if errorlevel 1 pause
