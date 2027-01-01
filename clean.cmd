@echo off
setlocal EnableExtensions
cd /d "%~dp0"

rem Borra compilaciones, distribuciones y temporales generados por el proyecto.
rem Uso:
rem   clean.cmd              borra artefactos y caches; conserva .venv
rem   clean.cmd all          borra tambien .venv y herramientas descargadas
rem   clean.cmd /nopause     no se detiene al final
rem No toca el codigo fuente, .git, docs, tests, presets.json ni la configuracion.

set "REMOVE_ALL=0"
set "NO_PAUSE=0"
for %%A in (%*) do (
  if /I "%%~A"=="all" set "REMOVE_ALL=1"
  if /I "%%~A"=="/all" set "REMOVE_ALL=1"
  if /I "%%~A"=="-all" set "REMOVE_ALL=1"
  if /I "%%~A"=="/nopause" set "NO_PAUSE=1"
  if /I "%%~A"=="-nopause" set "NO_PAUSE=1"
)
if defined FFGUI_NO_PAUSE set "NO_PAUSE=1"

echo Limpiando artefactos en %CD%
echo.

rem --- Directorios generados ---
for %%D in (build dist dist-new dist-ci dist-ci2 .tmp .pytest_cache .mypy_cache .ruff_cache .coverage htmlcov) do (
  if exist "%%~D" (
    echo [borra] %%~D\
    rd /s /q "%%~D" >nul 2>&1
  )
)

rem --- Otras distribuciones alternativas dist-* ---
for /d %%D in (dist-*) do (
  echo [borra] %%~nxD\
  rd /s /q "%%~D" >nul 2>&1
)

rem --- Instalador generado ---
if exist "installer\Output" (
  echo [borra] installer\Output\
  rd /s /q "installer\Output" >nul 2>&1
)

rem --- Specs de PyInstaller y log del lanzador de CI ---
for %%F in ("*.spec") do if exist "%%~F" (
  echo [borra] %%~nxF
  del /q "%%~F" >nul 2>&1
)
if exist ".tmp-run.log" (
  echo [borra] .tmp-run.log
  del /q ".tmp-run.log" >nul 2>&1
)

rem --- Caches de Python del proyecto, sin tocar .venv ---
for %%R in (core tests tools) do (
  del /s /q "%%R\*.pyc" >nul 2>&1
  del /s /q "%%R\*.pyo" >nul 2>&1
)
if exist "core" for /d /r "core" %%D in (__pycache__) do rd /s /q "%%D" >nul 2>&1
if exist "tests" for /d /r "tests" %%D in (__pycache__) do rd /s /q "%%D" >nul 2>&1
if exist "tools" for /d /r "tools" %%D in (__pycache__) do rd /s /q "%%D" >nul 2>&1
if exist "__pycache__" (
  echo [borra] __pycache__\
  rd /s /q "__pycache__" >nul 2>&1
)
del /q "*.pyc" >nul 2>&1
del /q "*.pyo" >nul 2>&1

if "%REMOVE_ALL%"=="1" (
  rem --- Modo all: entorno virtual y herramientas descargadas ---
  for %%D in (.venv tools\ffmpeg tools\nsis tools\InnoSetup tools\innoextract) do (
    if exist "%%~D" (
      echo [borra] %%~D\
      rd /s /q "%%~D" >nul 2>&1
    )
  )
) else (
  if exist ".venv" echo [conserva] .venv\  ^(usa "clean.cmd all" para borrarlo^)
)

echo.
echo Limpieza terminada.
if "%NO_PAUSE%"=="0" pause
exit /b 0
