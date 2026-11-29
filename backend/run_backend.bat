@echo off
setlocal
cd /d "%~dp0"

echo =============================================
echo   Starting VidyaTri Production Backend (FastAPI)
echo =============================================

echo [1/3] Verifying dependencies...
python -m pip install -q -r requirements.txt

echo [2/3] Verifying database migrations...
python -m alembic upgrade head

echo [3/3] Starting server on http://0.0.0.0:8000...
echo Local Docs:       http://localhost:8000/docs
echo Android Emulator: http://10.0.2.2:8000/docs
echo Health Check:     http://localhost:8000/
echo.

python -m uvicorn app.main:app --host 0.0.0.0 --port 8000 --reload
