<#
.SYNOPSIS
    Automatiza la validación headless, exportación Release para Windows x86_64 (embed_pck=true)
    y compilación del instalador sin privilegios de administrador (MIDival_Setup.exe) vía Inno Setup 7 / 6.

.PARAMETER GodotExe
    Ruta al ejecutable de consola de Godot 4.7.2.

.PARAMETER IsccExe
    Ruta opcional al compilador de línea de comandos de Inno Setup 7 / 6 (ISCC.exe). Tiene prioridad máxima.

.PARAMETER SkipExport
    Si se especifica, omite las pruebas headless y la exportación desde Godot, validando directamente
    dist/windows/MIDival.exe (> 10 MB) y compilando installer/MIDival_Installer.iss.
#>
[CmdletBinding()]
param(
    [string]$GodotExe = "C:\Users\FULLC\Downloads\Godot_v4.7.2-stable_win64_console.exe",
    [string]$IsccExe = "",
    [switch]$SkipExport
)

Set-StrictMode -Version Latest
$ErrorActionPreference = "Stop"

function Resolve-IsccExecutable {
    param([string]$ExplicitPath)

    $inspectedPaths = New-Object System.Collections.Generic.List[string]

    if (-not [string]::IsNullOrWhiteSpace($ExplicitPath)) {
        $inspectedPaths.Add($ExplicitPath)
        if (Test-Path -LiteralPath $ExplicitPath) {
            return [PSCustomObject]@{
                Path           = (Resolve-Path -LiteralPath $ExplicitPath).Path
                InspectedPaths = $inspectedPaths
            }
        }
        return [PSCustomObject]@{
            Path           = ""
            InspectedPaths = $inspectedPaths
        }
    }

    $programFiles = $env:ProgramFiles
    $programFilesX86 = ${env:ProgramFiles(x86)}
    $localAppData = $env:LOCALAPPDATA

    $fixedCandidates = New-Object System.Collections.Generic.List[string]
    if (-not [string]::IsNullOrWhiteSpace($programFiles)) {
        $fixedCandidates.Add((Join-Path $programFiles "Inno Setup 7\ISCC.exe"))
    }
    if (-not [string]::IsNullOrWhiteSpace($programFilesX86)) {
        $fixedCandidates.Add((Join-Path $programFilesX86 "Inno Setup 7\ISCC.exe"))
    }
    if (-not [string]::IsNullOrWhiteSpace($localAppData)) {
        $fixedCandidates.Add((Join-Path $localAppData "Programs\Inno Setup 7\ISCC.exe"))
    }
    if (-not [string]::IsNullOrWhiteSpace($programFiles)) {
        $fixedCandidates.Add((Join-Path $programFiles "Inno Setup 6\ISCC.exe"))
    }
    if (-not [string]::IsNullOrWhiteSpace($programFilesX86)) {
        $fixedCandidates.Add((Join-Path $programFilesX86 "Inno Setup 6\ISCC.exe"))
    }
    if (-not [string]::IsNullOrWhiteSpace($localAppData)) {
        $fixedCandidates.Add((Join-Path $localAppData "Programs\Inno Setup 6\ISCC.exe"))
    }

    foreach ($candidate in $fixedCandidates) {
        $inspectedPaths.Add($candidate)
        if (Test-Path -LiteralPath $candidate) {
            return [PSCustomObject]@{
                Path           = (Resolve-Path -LiteralPath $candidate).Path
                InspectedPaths = $inspectedPaths
            }
        }
    }

    $wildcardPatterns = New-Object System.Collections.Generic.List[string]
    if (-not [string]::IsNullOrWhiteSpace($programFiles)) {
        $wildcardPatterns.Add((Join-Path $programFiles "Inno Setup *\ISCC.exe"))
    }
    if (-not [string]::IsNullOrWhiteSpace($programFilesX86)) {
        $wildcardPatterns.Add((Join-Path $programFilesX86 "Inno Setup *\ISCC.exe"))
    }
    if (-not [string]::IsNullOrWhiteSpace($localAppData)) {
        $wildcardPatterns.Add((Join-Path $localAppData "Programs\Inno Setup *\ISCC.exe"))
    }

    $wildcardFiles = New-Object System.Collections.Generic.List[System.IO.FileInfo]
    foreach ($pattern in $wildcardPatterns) {
        $inspectedPaths.Add($pattern)
        $found = @(Get-ChildItem -Path $pattern -File -ErrorAction SilentlyContinue)
        foreach ($item in $found) {
            $wildcardFiles.Add($item)
        }
    }

    if ($wildcardFiles.Count -gt 0) {
        $sortedWildcardFiles = @(
            $wildcardFiles |
            Sort-Object -Property @{ Expression = { $_.Directory.Name }; Descending = $true }, @{ Expression = { $_.FullName }; Descending = $true }
        )
        foreach ($match in $sortedWildcardFiles) {
            if (Test-Path -LiteralPath $match.FullName) {
                return [PSCustomObject]@{
                    Path           = (Resolve-Path -LiteralPath $match.FullName).Path
                    InspectedPaths = $inspectedPaths
                }
            }
        }
    }

    $inspectedPaths.Add("PATH (Get-Command ISCC.exe)")
    $fromPath = Get-Command "ISCC.exe" -ErrorAction SilentlyContinue
    if ($null -ne $fromPath) {
        return [PSCustomObject]@{
            Path           = $fromPath.Source
            InspectedPaths = $inspectedPaths
        }
    }

    return [PSCustomObject]@{
        Path           = ""
        InspectedPaths = $inspectedPaths
    }
}

$repoRoot = (Resolve-Path -LiteralPath (Join-Path $PSScriptRoot "..")).Path
$distWindowsDir = Join-Path $repoRoot "dist\windows"
$distInstallerDir = Join-Path $repoRoot "dist\installer"
$exportedExePath = Join-Path $distWindowsDir "MIDival.exe"
$issScriptPath = Join-Path $repoRoot "installer\MIDival_Installer.iss"
$installerExePath = Join-Path $distInstallerDir "MIDival_Setup.exe"
$minExeBytes = 10 * 1024 * 1024

Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "  MIDival - Build de Producción Windows x86_64 + Instalador" -ForegroundColor Cyan
Write-Host "============================================================" -ForegroundColor Cyan
Write-Host "Proyecto : $repoRoot"
if ($SkipExport) {
    Write-Host "Modo     : -SkipExport (omite pruebas headless y exportación desde Godot)"
}
else {
    Write-Host "Godot    : $GodotExe"
    if (-not (Test-Path -LiteralPath $GodotExe)) {
        Write-Error "No se encontró el ejecutable de Godot en: $GodotExe`nPasa la ruta correcta con -GodotExe `"C:\ruta\a\Godot_console.exe`"."
        exit 1
    }
}

if (-not (Test-Path -LiteralPath $issScriptPath)) {
    Write-Error "No se encontró el script de Inno Setup en: $issScriptPath"
    exit 1
}

# 1. Crear carpetas de salida dist/windows y dist/installer si no existen
New-Item -ItemType Directory -Path $distWindowsDir -Force | Out-Null
New-Item -ItemType Directory -Path $distInstallerDir -Force | Out-Null

Push-Location -LiteralPath $repoRoot
try {
    if (-not $SkipExport) {
        # 2. Ejecutar suite de pruebas automatizadas en modo headless antes de exportar
        Write-Host "`n[1/4] Ejecutando suite de pruebas automatizadas (headless)..." -ForegroundColor Yellow
        & $GodotExe --headless --path . "res://tests/AutomatedTestRunner.tscn"
        if ($LASTEXITCODE -ne 0) {
            Write-Error "La suite de pruebas automatizadas falló (exit code $LASTEXITCODE). Exportación abortada."
            exit $LASTEXITCODE
        }
        Write-Host "[OK] Suite de pruebas automatizadas aprobada al 100%." -ForegroundColor Green

        # 3. Exportar ejecutable Release para Windows Desktop (embed_pck=true)
        Write-Host "`n[2/4] Exportando 'Windows Desktop' -> dist/windows/MIDival.exe..." -ForegroundColor Yellow
        if (Test-Path -LiteralPath $exportedExePath) {
            Remove-Item -LiteralPath $exportedExePath -Force
        }

        & $GodotExe --headless --path . --export-release "Windows Desktop" "dist/windows/MIDival.exe"
        $exportExitCode = $LASTEXITCODE

        if ($exportExitCode -ne 0 -or -not (Test-Path -LiteralPath $exportedExePath)) {
            Write-Host "`n[ERROR] Falló la exportación Release desde Godot (exit code $exportExitCode)." -ForegroundColor Red
            Write-Host "Verifica que las Export Templates de Godot 4.7.2 estén instaladas:" -ForegroundColor Yellow
            Write-Host "  1. Abre Godot 4.7.2 -> Editor -> Manage Export Templates -> Download and Install." -ForegroundColor Yellow
            Write-Host "  2. O extrae las plantillas en: $env:APPDATA\Godot\export_templates\4.7.2.stable\" -ForegroundColor Yellow
            exit 1
        }
    }
    else {
        Write-Host "`n[1/4] Omitido (-SkipExport): pruebas automatizadas headless." -ForegroundColor DarkYellow
        Write-Host "[2/4] Omitido (-SkipExport): exportación desde Godot (se usará dist/windows/MIDival.exe existente)." -ForegroundColor DarkYellow
    }

    # 4. Validar existencia y tamaño mínimo (> 10 MB) del ejecutable con PCK embebido
    Write-Host "`n[3/4] Validando ejecutable exportado..." -ForegroundColor Yellow
    if (-not (Test-Path -LiteralPath $exportedExePath)) {
        Write-Error "No se encontró el ejecutable exportado en: $exportedExePath`nEjecuta este script sin -SkipExport para exportarlo primero desde Godot."
        exit 1
    }

    $exeInfo = Get-Item -LiteralPath $exportedExePath
    $exeSizeMb = [Math]::Round($exeInfo.Length / 1MB, 2)
    if ($exeInfo.Length -le $minExeBytes) {
        Write-Error "El ejecutable '$exportedExePath' pesa solo $exeSizeMb MB (se esperaba > 10 MB con embed_pck=true). Verifica export_presets.cfg y las Export Templates."
        exit 1
    }
    Write-Host "[OK] Ejecutable válido: $($exeInfo.FullName) ($exeSizeMb MB)" -ForegroundColor Green

    # 5. Buscar Inno Setup 7 / 6 (ISCC.exe) y compilar el instalador MIDival_Setup.exe
    Write-Host "`n[4/4] Compilando instalador con Inno Setup 7 / 6 (ISCC.exe)..." -ForegroundColor Yellow
    $isccResolution = Resolve-IsccExecutable -ExplicitPath $IsccExe
    $resolvedIscc = $isccResolution.Path
    if ([string]::IsNullOrWhiteSpace($resolvedIscc)) {
        Write-Host "`n[ERROR] No se encontró Inno Setup 7 / 6 (ISCC.exe)." -ForegroundColor Red
        Write-Host "Rutas inspeccionadas:" -ForegroundColor Yellow
        foreach ($inspectedPath in $isccResolution.InspectedPaths) {
            Write-Host "  - $inspectedPath" -ForegroundColor Yellow
        }
        Write-Host "Cómo instalarlo (incluso sin privilegios de administrador):" -ForegroundColor Yellow
        Write-Host "  - Descarga Inno Setup 7 / 6 desde https://jrsoftware.org/isdl.php y elige 'Install for me only'" -ForegroundColor Yellow
        Write-Host "  - O ejecuta: winget install JRSoftware.InnoSetup" -ForegroundColor Yellow
        Write-Host "  - Luego vuelve a ejecutar este script (o pasa -IsccExe `"C:\ruta\a\ISCC.exe`")." -ForegroundColor Yellow
        exit 1
    }

    Write-Host "ISCC.exe : $resolvedIscc"
    & $resolvedIscc $issScriptPath
    if ($LASTEXITCODE -ne 0) {
        Write-Error "ISCC.exe terminó con error (exit code $LASTEXITCODE)."
        exit $LASTEXITCODE
    }

    if (-not (Test-Path -LiteralPath $installerExePath)) {
        Write-Error "ISCC.exe finalizó pero no se generó el archivo esperado: $installerExePath"
        exit 1
    }

    $setupInfo = Get-Item -LiteralPath $installerExePath
    $setupSizeMb = [Math]::Round($setupInfo.Length / 1MB, 2)

    Write-Host "`n============================================================" -ForegroundColor Green
    Write-Host "  BUILD COMPLETADO CON ÉXITO" -ForegroundColor Green
    Write-Host "  Ejecutable : $($exeInfo.FullName) ($exeSizeMb MB)" -ForegroundColor Green
    Write-Host "  Instalador : $($setupInfo.FullName) ($setupSizeMb MB)" -ForegroundColor Green
    Write-Host "============================================================" -ForegroundColor Green
    exit 0
}
finally {
    Pop-Location
}
