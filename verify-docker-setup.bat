@echo off
REM 🐳 Docker Setup Verification Script (Windows)
REM This script checks if everything is ready to run the application in Docker

setlocal enabledelayedexpansion

echo ==================================================
echo Docker Setup Verification
echo ==================================================
echo.

set CHECKS_PASSED=0
set CHECKS_FAILED=0

echo 1. Checking Docker Installation...
echo ---

REM Check Docker
where docker >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('docker --version') do set DOCKER_VERSION=%%i
    echo [OK] Docker installed: !DOCKER_VERSION!
    set /a CHECKS_PASSED+=1
) else (
    echo [FAIL] Docker not found
    echo        Install from: https://www.docker.com/products/docker-desktop
    set /a CHECKS_FAILED+=1
)

REM Check Docker Compose
where docker-compose >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    for /f "tokens=*" %%i in ('docker-compose --version') do set COMPOSE_VERSION=%%i
    echo [OK] Docker Compose installed: !COMPOSE_VERSION!
    set /a CHECKS_PASSED+=1
) else (
    echo [FAIL] Docker Compose not found
    set /a CHECKS_FAILED+=1
)

echo.
echo 2. Checking Project Files...
echo ---

set PROJECT_DIR=C:\Users\%USERNAME%\Desktop\internshalaAssignment

if exist "!PROJECT_DIR!" (
    echo [OK] Project directory found: !PROJECT_DIR!
    set /a CHECKS_PASSED+=1
) else (
    echo [FAIL] Project directory not found: !PROJECT_DIR!
    set /a CHECKS_FAILED+=1
)

REM Check critical files
if exist "!PROJECT_DIR!\docker-compose.yml" (
    echo [OK] Found: docker-compose.yml
    set /a CHECKS_PASSED+=1
) else (
    echo [FAIL] Missing: docker-compose.yml
    set /a CHECKS_FAILED+=1
)

if exist "!PROJECT_DIR!\Dockerfile.backend" (
    echo [OK] Found: Dockerfile.backend
    set /a CHECKS_PASSED+=1
) else (
    echo [FAIL] Missing: Dockerfile.backend
    set /a CHECKS_FAILED+=1
)

if exist "!PROJECT_DIR!\backend\app.py" (
    echo [OK] Found: backend\app.py
    set /a CHECKS_PASSED+=1
) else (
    echo [FAIL] Missing: backend\app.py
    set /a CHECKS_FAILED+=1
)

if exist "!PROJECT_DIR!\Wav2Lip\checkpoints\wav2lip_gan.pth" (
    echo [OK] Found: Wav2Lip checkpoint
    set /a CHECKS_PASSED+=1
) else (
    echo [FAIL] Missing: Wav2Lip checkpoint
    set /a CHECKS_FAILED+=1
)

echo.
echo 3. Checking Docker Daemon...
echo ---

docker ps >nul 2>nul
if %ERRORLEVEL% EQU 0 (
    echo [OK] Docker daemon is running
    set /a CHECKS_PASSED+=1
) else (
    echo [FAIL] Docker daemon is not running
    echo        Try: Start Docker Desktop application
    set /a CHECKS_FAILED+=1
)

echo.
echo 4. Checking Network Ports...
echo ---

netstat -ano | findstr :80 >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [OK] Port 80 is available
    set /a CHECKS_PASSED+=1
) else (
    echo [WARN] Port 80 might be in use
)

netstat -ano | findstr :5000 >nul 2>nul
if %ERRORLEVEL% NEQ 0 (
    echo [OK] Port 5000 is available
    set /a CHECKS_PASSED+=1
) else (
    echo [WARN] Port 5000 might be in use
)

echo.
echo ==================================================
echo Verification Summary
echo ==================================================
echo Passed: %CHECKS_PASSED%
echo Failed: %CHECKS_FAILED%
echo.

if %CHECKS_FAILED% EQU 0 (
    echo [SUCCESS] All checks passed! Ready to run.
    echo.
    echo Next steps:
    echo 1. Open PowerShell/CMD
    echo 2. cd %PROJECT_DIR%
    echo 3. docker-compose up --build
    echo 4. Open http://localhost in your browser
    echo.
) else (
    echo [ERROR] Some checks failed. Please fix the issues above.
    echo.
    echo Getting help:
    echo - Docker installation: https://docs.docker.com/get-docker/
    echo - Troubleshooting: See DOCKER_TROUBLESHOOTING.md
    echo.
)

pause
