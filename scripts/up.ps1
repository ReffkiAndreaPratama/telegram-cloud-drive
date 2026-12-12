# Nyalakan Docker Desktop bila perlu, lalu jalankan Teldrive.
# Pemakaian: .\scripts\up.ps1

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)

docker info *> $null
if ($LASTEXITCODE -ne 0) {
    $dockerDesktop = "C:\Program Files\Docker\Docker\Docker Desktop.exe"
    if (-not (Test-Path $dockerDesktop)) {
        throw "Docker Desktop tidak ditemukan. Install dulu: https://www.docker.com/products/docker-desktop/"
    }
    Write-Host "Menyalakan Docker Desktop..."
    Start-Process $dockerDesktop
    $ready = $false
    for ($i = 0; $i -lt 60; $i++) {
        Start-Sleep -Seconds 5
        docker info *> $null
        if ($LASTEXITCODE -eq 0) { $ready = $true; break }
    }
    if (-not $ready) { throw "Docker engine tidak siap setelah 5 menit." }
}

docker compose up -d
Write-Host ""
Write-Host "Teldrive berjalan. Buka: http://127.0.0.1:8090"
