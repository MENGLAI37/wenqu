#!/bin/bash
echo "============================================================"
echo "  问渠 WenQu - Quick Setup"
echo "  问渠那得清如许，为有源头活水来"
echo "============================================================"
echo

echo "[1/4] Checking Python..."
if ! python3 --version &>/dev/null; then
    echo "ERROR: Python not found. Please install Python 3.11+."
    exit 1
fi
python3 --version
echo "OK"
echo

echo "[2/4] Installing backend dependencies..."
cd backend
pip3 install -r requirements.txt
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to install backend dependencies."
    cd ..
    exit 1
fi
cd ..
echo "OK"
echo

echo "[3/4] Checking Node.js..."
if ! node --version &>/dev/null; then
    echo "WARNING: Node.js not found. Frontend will not be available."
    echo "Install from: https://nodejs.org"
else
    node --version
    echo "OK"
    echo
    echo "[4/4] Installing frontend dependencies..."
    cd frontend
    npm install
    if [ $? -ne 0 ]; then
        echo "WARNING: Failed to install frontend dependencies."
    fi
    cd ..
    echo "OK"
fi
echo

echo "============================================================"
echo "  Setup Complete!"
echo "============================================================"
echo
echo "Next steps:"
echo "  1. cp .env.example .env  # Configure your settings"
echo "  2. Initialize DB: see database/README.md"
echo "  3. Start backend:  cd backend && python3 main.py"
echo "  4. Start frontend: cd frontend && npm run dev"
echo
echo "Or use Docker: docker-compose up -d"
echo