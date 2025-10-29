@echo off
REM Medication Management Server Startup Script for Windows
REM This script automates the server setup and launch process

echo 🏥 Medication Management Server Startup
echo =======================================
echo.

REM Check if Python is installed
python --version >nul 2>&1
if errorlevel 1 (
    echo ❌ Python is not installed. Please install Python 3.9 or higher.
    pause
    exit /b 1
)

echo ✅ Python found
echo.

REM Check if virtual environment exists
if not exist "venv\" (
    echo 📦 Creating virtual environment...
    python -m venv venv
    echo ✅ Virtual environment created
    echo.
)

REM Activate virtual environment
echo 🔧 Activating virtual environment...
call venv\Scripts\activate.bat
echo ✅ Virtual environment activated
echo.

REM Install/update dependencies
echo 📥 Installing dependencies...
pip install -q --upgrade pip
pip install -q -r requirements.txt
echo ✅ Dependencies installed
echo.

REM Check if database exists
if not exist "medication_management.db" (
    echo 🗄️  Database will be created on first run
) else (
    echo 🗄️  Database found: medication_management.db
)
echo.

REM Start the server
echo 🚀 Starting FastAPI server...
echo.
echo 📡 Server will be available at:
echo    - Main API: http://localhost:8000
echo    - API Docs: http://localhost:8000/docs
echo    - ReDoc: http://localhost:8000/redoc
echo.
echo Press Ctrl+C to stop the server
echo =======================================
echo.

python main.py
