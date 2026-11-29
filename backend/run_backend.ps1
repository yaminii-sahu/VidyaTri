# VidyaTri Production Backend Startup Script
# Automatically launches the FastAPI server with 0.0.0.0 binding (accessible to emulators & network)

$ErrorActionPreference = "Stop"
$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition
Set-Location $ScriptDir

Write-Host "=============================================" -ForegroundColor Cyan
Write-Host "  Starting VidyaTri Production Backend (FastAPI)" -ForegroundColor Cyan
Write-Host "=============================================" -ForegroundColor Cyan

# 1. Check Python
$PythonCmd = (Get-Command python -ErrorAction SilentlyContinue).Source
if (-not $PythonCmd) {
    Write-Error "Python 3 is required but not found in PATH."
    exit 1
}

# 2. Check dependencies
Write-Host "[1/3] Checking dependencies..." -ForegroundColor Yellow
python -m pip install -q -r requirements.txt

# 3. Apply DB migrations
Write-Host "[2/3] Verifying database migrations..." -ForegroundColor Yellow
python -m alembic upgrade head

# 4. Launch Uvicorn with auto-reload and all-interfaces binding
Write-Host "[3/3] Starting server on http://0.0.0.0:8000..." -ForegroundColor Green
Write-Host "Local Docs:       http://localhost:8000/docs" -ForegroundColor White
Write-Host "Android Emulator: http://10.0.2.2:8000/docs" -ForegroundColor White
Write-Host "Health check:     http://localhost:8000/" -ForegroundColor White
Write-Host "Press Ctrl+C to stop." -ForegroundColor Gray

python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
