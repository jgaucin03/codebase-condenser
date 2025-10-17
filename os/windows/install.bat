@echo off
echo ========================================
echo Codebase Condenser - Installation Check
echo ========================================
echo.

:: Check if Python is installed
python --version >nul 2>&1
if %errorlevel% == 0 (
    echo [OK] Python is installed:
    python --version
    echo.
    goto :test_script
)

py --version >nul 2>&1
if %errorlevel% == 0 (
    echo [OK] Python is installed:
    py --version
    echo.
    echo Note: Use 'py' instead of 'python' on this system
    echo.
    goto :test_script
)

echo [ERROR] Python is not installed or not in PATH
echo.
echo Please install Python from: https://www.python.org/downloads/
echo Make sure to check "Add Python to PATH" during installation
echo.
pause
exit /b 1

:test_script
echo Testing codebase_condenser.py...
echo.
python codebase_condenser.py --show-defaults >nul 2>&1
if %errorlevel% == 0 goto :success

py codebase_condenser.py --show-defaults >nul 2>&1
if %errorlevel% == 0 goto :success_py

echo [ERROR] Script test failed
echo.
echo Trying to run the script to see the error:
python codebase_condenser.py --show-defaults
echo.
pause
exit /b 1

:success
echo.
echo ========================================
echo [SUCCESS] Installation is working!
echo ========================================
echo.
echo Quick start:
echo   python codebase_condenser.py . -o CODEBASE.md
echo.
echo Or use the batch file:
echo   condensecode.bat . -o CODEBASE.md
echo.
echo To make it globally available:
echo   1. Add this directory to your PATH
echo   2. See SETUP.md for detailed instructions
echo.
pause
exit /b 0

:success_py
echo.
echo ========================================
echo [SUCCESS] Installation is working!
echo ========================================
echo.
echo Quick start:
echo   py codebase_condenser.py . -o CODEBASE.md
echo.
echo Note: Update condensecode.bat to use 'py' instead of 'python'
echo.
echo To make it globally available:
echo   1. Add this directory to your PATH
echo   2. See SETUP.md for detailed instructions
echo.
pause
exit /b 0

