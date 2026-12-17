$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

Write-Host "=== Сборка sync_music.ps1 в MusicSync.exe ===" -ForegroundColor Cyan

if (-not (Test-Path ".\sync_music.ps1")) {
    Write-Host "Ошибка: файл sync_music.ps1 не найден рядом со сборщиком!" -ForegroundColor Red
    Read-Host "Нажми Enter"
    exit 1
}

[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12

if (-not (Get-Module -ListAvailable -Name ps2exe)) {
    Write-Host "Устанавливаю модуль ps2exe из PowerShell Gallery..." -ForegroundColor Yellow
    Install-PackageProvider -Name NuGet -MinimumVersion 2.8.5.201 -Force -Scope CurrentUser | Out-Null
    Install-Module -Name ps2exe -Force -Scope CurrentUser
}

Import-Module ps2exe

# Ищем .ico файл в папке (приоритет у icon.ico, иначе берём любой найденный .ico)
$iconFile = $null
if (Test-Path ".\icon.ico") {
    $iconFile = (Resolve-Path ".\icon.ico").Path
} else {
    $anyIco = Get-ChildItem -Filter *.ico | Select-Object -First 1
    if ($anyIco) {
        $iconFile = $anyIco.FullName
    }
}

$params = @{
    InputFile  = ".\sync_music.ps1"
    OutputFile = ".\MusicSync.exe"
    Title      = "Minecraft Music Sync"
    Version    = "1.0.0.0"
}

if ($iconFile) {
    Write-Host "Вшиваю иконку: $(Split-Path -Leaf $iconFile)" -ForegroundColor Green
    $params["IconFile"] = $iconFile
} else {
    Write-Host "Файл .ico не найден в папке — собираю со стандартной иконкой..." -ForegroundColor Yellow
}

Invoke-ps2exe @params

Write-Host ""
Write-Host "Готово! Собран файл MusicSync.exe — его можно сразу скидывать друзьям." -ForegroundColor Green
Read-Host "Нажми Enter для выхода"
