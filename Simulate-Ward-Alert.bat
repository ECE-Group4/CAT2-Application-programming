@echo off
setlocal
title HBMS - Simulate Ward Terminal Alert

echo ================================================================================
echo   HBMS - SIMULATE WARD NETWORK ALERT
echo ================================================================================
echo.

cd /d "%~dp0"

echo Generating urgent clinical alert for ICU Ventilator (ASSET-VENT-001)...

powershell -NoProfile -ExecutionPolicy Bypass -Command ^
