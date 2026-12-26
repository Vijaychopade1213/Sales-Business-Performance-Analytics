@echo off
setlocal
cd /d "%~dp0"
"venv\Scripts\python.exe" -B "scripts\run_excel_report.py"
if errorlevel 1 (
  echo Build failed. See excel\run_logs for details.
  if /i not "%~1"=="--test" pause
  exit /b 1
)
echo Report ready in excel\Sales_Automated.xlsx
if /i not "%~1"=="--test" pause
