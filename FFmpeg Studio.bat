@echo off
setlocal
cd /d "%~dp0"

rem Entorno virtual local .venv: se crea/actualiza solo si hace falta.
where powershell >nul 2>nul
if errorlevel 1 (
  echo ERROR: Se necesita Windows PowerShell para preparar el entorno virtual.
  pause
  exit /b 1
)
echo Preparando el entorno virtual .venv...
powershell -NoProfile -ExecutionPolicy Bypass -File "tools\ensure-venv.ps1" >nul
if errorlevel 1 (
  echo No se pudo preparar el entorno virtual .venv. Detalles:
  powershell -NoProfile -ExecutionPolicy Bypass -File "tools\ensure-venv.ps1"
  pause
  exit /b 1
)

set "PYW=%CD%\.venv\Scripts\pythonw.exe"
if not exist "%PYW%" (
  echo No se encuentra pythonw.exe en .venv.
  pause
  exit /b 1
)

start "" "%PYW%" "%~dp0app.py" %*
exit /b 0
