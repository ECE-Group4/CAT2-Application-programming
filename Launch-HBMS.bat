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
