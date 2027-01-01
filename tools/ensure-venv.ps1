#Requires -Version 5.1
<#
  Crea o actualiza el entorno virtual local .venv e instala las dependencias.
  Lo usan build.bat, FFmpeg Studio.bat, tools\run-ci.ps1 y tools\check-env.ps1.

  Uso:
    powershell -ExecutionPolicy Bypass -File tools\ensure-venv.ps1
    ... -Rebuild    borra .venv y lo crea de nuevo
    ... -Upgrade    reinstala/actualiza las dependencias

  Elige como base el primer Python compatible del lanzador 'py' (3.10, 3.12, 3.11, 3.13);
  si no existe, usa el 'python' del PATH. Asi da igual que version sea la predeterminada.
#>
param([switch]$Rebuild, [switch]$Upgrade)

$ErrorActionPreference = "Continue"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$venvDir = Join-Path $root ".venv"
$venvPython = Join-Path $venvDir "Scripts\python.exe"
$marker = Join-Path $venvDir ".ffgui-deps"

if ($Rebuild -and (Test-Path $venvDir)) {
    Write-Host "Borrando .venv existente..."
    Remove-Item $venvDir -Recurse -Force
}

if (-not (Test-Path $venvPython)) {
    $baseKind = $null
    $base = $null
    $baseVer = $null
    $launcher = Get-Command py -ErrorAction SilentlyContinue
    if ($launcher) {
        foreach ($ver in @("-3.10", "-3.12", "-3.11", "-3.13")) {
            & $launcher.Source $ver -c "import sys" 2>$null
            if ($LASTEXITCODE -eq 0) {
                $baseKind = "py"
                $base = $launcher.Source
                $baseVer = $ver
                break
            }
        }
    }
    if (-not $base) {
        $command = Get-Command python -ErrorAction SilentlyContinue
        if ($command) {
            $baseKind = "python"
            $base = $command.Source
        }
    }
    if (-not $base) {
        throw "No se encuentra Python. Instala Python 3.10-3.13 (python.org) o el lanzador 'py'."
    }

    if ($baseKind -eq "py") {
        Write-Host "Creando .venv con $base $baseVer ..."
        & $base $baseVer -m venv $venvDir
    }
    else {
        Write-Host "Creando .venv con $base ..."
        & $base -m venv $venvDir
    }
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $venvPython)) {
        throw "No se pudo crear el entorno virtual (python -m venv .venv)."
    }
}

$py = $venvPython
$reqFiles = @("requirements.txt", "requirements-dev.txt")
$hash = (($reqFiles | ForEach-Object { (Get-FileHash -Algorithm SHA256 $_).Hash }) -join "")
$current = ""
if (Test-Path $marker) { $current = (Get-Content $marker -Raw).Trim() }

& $py -c "import webview, pythonnet, clr_loader, PyInstaller" 2>$null
$importsOk = ($LASTEXITCODE -eq 0)

if ($Upgrade -or -not $importsOk -or $current -ne $hash) {
    Write-Host "Instalando dependencias en .venv (puede tardar la primera vez)..."
    & $py -m pip install --quiet --disable-pip-version-check --upgrade pip
    & $py -m pip install --quiet --disable-pip-version-check -r requirements.txt -r requirements-dev.txt
    if ($LASTEXITCODE -ne 0) {
        throw "No se pudieron instalar las dependencias. Revisa la conexion y que el Python base sea 3.10-3.13."
    }
    & $py -c "import webview, pythonnet, clr_loader, PyInstaller" 2>$null
    if ($LASTEXITCODE -ne 0) {
        throw "Las dependencias se instalaron pero no se pueden importar en .venv."
    }
    Set-Content -Path $marker -Value $hash -Encoding Ascii
}
else {
    Write-Host "Dependencias de .venv al dia."
}

Write-Host "Entorno virtual listo: $py"
Write-Output $py
