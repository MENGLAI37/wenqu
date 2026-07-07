@echo off
chcp 65001 >nul
echo ============================================================
echo   问渠 WenQu - Quick Setup
echo   问渠那得清如许，为有源头活水来
echo ============================================================
echo.

echo [1/4] Checking Python...
python --version
if errorlevel 1 (
    echo ERROR: Python not found. Please install Python 3.11+.
    pause
    exit /b 1
)
echo OK
echo.

echo [2/4] Installing backend dependencies...
cd backend
pip install -r requirements.txt
if errorlevel 1 (
    echo ERROR: Failed to install backend dependencies.
    cd ..
    pause
    exit /b 1
)
cd ..
echo OK
echo.

echo [3/4] Checking Node.js...
node --version
if errorlevel 1 (
    echo WARNING: Node.js not found. Frontend will not be available.
    echo You can install Node.js from https://nodejs.org
) else (
    echo OK
    echo.
    echo [4/4] Installing frontend dependencies...
    cd frontend
    call npm install
    if errorlevel 1 (
        echo WARNING: Failed to install frontend dependencies.
    )
    cd ..
    echo OK
)
echo.

echo ============================================================
echo   Setup Complete!
echo ============================================================
echo.
echo Next steps:
echo   1. Copy .env.example to .env and configure your settings
echo   2. Initialize database: see database/README.md
echo   3. Start backend:  cd backend  ^&^& python main.py
echo   4. Start frontend: cd frontend ^&^& npm run dev
echo.
echo Or use Docker: docker-compose up -d
echo.
pause