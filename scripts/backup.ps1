# Backup database Teldrive dan file .env (kunci rahasia).
# Pemakaian: .\scripts\backup.ps1 [-OutDir backups]

param([string]$OutDir = "backups")

$ErrorActionPreference = "Stop"
Set-Location (Split-Path $PSScriptRoot -Parent)

if (-not (Test-Path ".env")) { throw ".env tidak ditemukan. Jalankan dari folder project teldrive." }
New-Item -ItemType Directory -Force -Path $OutDir | Out-Null
$stamp = Get-Date -Format "yyyyMMdd-HHmmss"
$sqlFile = Join-Path $OutDir "teldrive-$stamp.sql"

# Redirect lewat cmd agar output pg_dumpall tersimpan byte-per-byte (tidak rusak encoding).
cmd /c "docker compose exec -T postgres pg_dumpall -U teldrive > `"$sqlFile`""
if ($LASTEXITCODE -ne 0) { throw "pg_dumpall gagal." }

Copy-Item ".env" (Join-Path $OutDir "env-$stamp.backup")

Write-Host "Backup selesai di folder '$OutDir':"
Write-Host "  - $sqlFile"
Write-Host "  - env-$stamp.backup"
Write-Host ""
Write-Host "PENTING: simpan file .env di tempat aman. Tanpa DATA_KEY, data tidak bisa dibuka lagi."
