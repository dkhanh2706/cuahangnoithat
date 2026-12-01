# Cai dat (chay lai nhieu lan duoc): powershell -ExecutionPolicy Bypass -File .\setup.ps1
$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

foreach ($tool in "python", "node", "npm") {
    if (-not (Get-Command $tool -ErrorAction SilentlyContinue)) {
        throw "Chua cai '$tool'. Xem muc 'Cai nhanh' trong README.md."
    }
}
function Assert-Ok { if ($LASTEXITCODE -ne 0) { throw "Buoc tren bi loi, xem thong bao phia tren." } }

if (-not (Test-Path .venv)) { python -m venv .venv; Assert-Ok }
.\.venv\Scripts\python.exe -m pip install -r backend\requirements.txt; Assert-Ok
npm --prefix frontend ci; Assert-Ok
.\.venv\Scripts\python.exe -B backend\setup_project.py; Assert-Ok
