@echo off
setlocal enabledelayedexpansion
title Hospital Biomedical Maintenance System (HBMS) - Launcher

echo ================================================================================
echo   HOSPITAL BIOMEDICAL MAINTENANCE SYSTEM (HBMS) - WINDOWS LAUNCHER
echo   County Referral Hospital Biomedical Equipment Maintenance ^& SLA
echo ================================================================================
echo.

cd /d "%~dp0"

:: 1. Check / Create Microsoft Access Database (.accdb or .mdb)
set "ACCDB_PATH=%~dp0HBMS\database\HBMS.accdb"
set "MDB_PATH=%~dp0HBMS\database\HBMS.mdb"
if not exist "%ACCDB_PATH%" if not exist "%MDB_PATH%" (
    echo [*] Microsoft Access database not found. Initializing database and synthetic data...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0HBMS\database\Create-HBMSDatabase.ps1"
    if errorlevel 1 (
        echo [!] Database creation encountered an error.
        pause
        exit /b 1
    )
)
if exist "%ACCDB_PATH%" (
    echo [OK] Access database located at %ACCDB_PATH%
) else if exist "%MDB_PATH%" (
    echo [OK] Access database located at %MDB_PATH%
)

:: 2. Check / Build Visual Basic .NET Desktop Executable
set "EXE_PATH=%~dp0HBMS\desktop\HBMS.Desktop\bin\Release\net8.0-windows\HBMS.Desktop.exe"
if not exist "%EXE_PATH%" set "EXE_PATH=%~dp0HBMS\desktop\HBMS.Desktop\bin\Debug\net8.0-windows\HBMS.Desktop.exe"
if not exist "%EXE_PATH%" set "EXE_PATH=%~dp0HBMS\desktop\HBMS.Desktop\bin\Release\net48-windows\HBMS.Desktop.exe"

if not exist "%EXE_PATH%" (
    echo [*] Building Visual Basic .NET Desktop Application...
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0HBMS\scripts\build-desktop.ps1"
    if exist "%~dp0HBMS\desktop\HBMS.Desktop\bin\Release\net8.0-windows\HBMS.Desktop.exe" (
        set "EXE_PATH=%~dp0HBMS\desktop\HBMS.Desktop\bin\Release\net8.0-windows\HBMS.Desktop.exe"
    ) else (
        set "EXE_PATH=%~dp0HBMS\desktop\HBMS.Desktop\bin\Release\net48-windows\HBMS.Desktop.exe"
    )
)

:: 3. Open Executive Web Portal in Default Browser
echo [*] Launching Executive Management Portal in default web browser...
start "" "%~dp0HBMS\portal\index.html"

:: 4. Launch Desktop Windows Forms Application
echo [*] Launching HBMS Desktop Operations Console...
echo.
echo ================================================================================
echo   DEFAULT INITIAL LOGIN CREDENTIALS:
echo     Username: admin
echo     Password: ChangeMe123!
echo ================================================================================
echo.

if exist "%EXE_PATH%" (
    start "" "%EXE_PATH%"
    echo [OK] Application launched successfully: %EXE_PATH%
) else (
    echo [!] Desktop executable was not built. Check HBMS\scripts\build-desktop.ps1 output.
    pause
    exit /b 1
)

timeout /t 3 >nul
exit /b 0
