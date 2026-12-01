# Mo backend va frontend trong hai cua so rieng.
$ErrorActionPreference = "Stop"
if (-not (Test-Path "$PSScriptRoot\.venv")) { throw "Chua cai dat. Chay setup.ps1 truoc." }
Start-Process powershell -WorkingDirectory "$PSScriptRoot\backend" -ArgumentList "-NoExit", "-Command", "..\.venv\Scripts\python.exe -B -m uvicorn main:app --reload --port 8000"
Start-Process powershell -WorkingDirectory "$PSScriptRoot\frontend" -ArgumentList "-NoExit", "-Command", "npm run dev"
Write-Host "Cua hang: http://localhost:5175   Quan tri: http://localhost:5175/admin"
