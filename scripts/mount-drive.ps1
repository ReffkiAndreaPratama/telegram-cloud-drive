# Mount Teldrive sebagai drive Windows (butuh rclone + WinFsp).
# Pemakaian: .\scripts\mount-drive.ps1 [-Drive T:] [-CacheSize 20G]

param(
    [string]$Drive = "T:",
    [string]$CacheSize = "20G"
)

$ErrorActionPreference = "Stop"

if (-not (Get-Command rclone -ErrorAction SilentlyContinue)) {
    throw "rclone belum terpasang. Download: https://rclone.org/downloads/"
}

$rcloneConf = Join-Path $env:APPDATA "rclone\rclone.conf"
if (-not (Test-Path $rcloneConf)) {
    throw "Buat dulu $rcloneConf dari rclone.conf.example dan isi api_key."
}

$cacheDir = Join-Path $env:LOCALAPPDATA "teldrive-vfs"
New-Item -ItemType Directory -Force -Path $cacheDir | Out-Null

Write-Host "Mount teldrive: ke $Drive (Ctrl+C untuk berhenti)..."
rclone mount teldrive: $Drive --vfs-cache-mode full --vfs-cache-max-size $CacheSize --cache-dir $cacheDir
