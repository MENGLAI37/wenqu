@echo off
echo ===============================================
echo     Power Plant AI Query Assistant v2.0
echo ===============================================
echo.

echo Starting backend server (FastAPI on port 8001)...
start "FastAPI Server" cmd /k "python -m uvicorn main:app --host 0.0.0.0 --port 8001"

timeout /t 3 /nobreak >nul

echo Starting frontend server (Vue on port 5173)...
cd frontend
if not exist "node_modules" (
    echo Installing frontend dependencies...
    npm install --registry=https://registry.npmmirror.com
)
npm run dev