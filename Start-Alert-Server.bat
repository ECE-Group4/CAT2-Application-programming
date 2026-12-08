@echo off
setlocal
title HBMS - Biomedical Workshop Java TCP Alert Server (Port 5055)

echo ================================================================================
echo   HBMS - BIOMEDICAL WORKSHOP JAVA TCP ALERT SERVER (PORT 5055)
echo ================================================================================
echo.

cd /d "%~dp0"

where java >nul 2>nul
if errorlevel 1 (
    echo [!] Java 17+ runtime not detected in PATH.
    echo     Install JDK 17+ ^(e.g. winget install EclipseAdoptium.Temurin.17.JDK^)
    echo     and re-run this script to start the TCP alert server.
    pause
    exit /b 1
)

if exist "HBMS\java\target\hbms-alerts-1.0.0.jar" (
    java -jar "HBMS\java\target\hbms-alerts-1.0.0.jar" --server --host 0.0.0.0 --port 5055 --inbox "HBMS\integration\inbox\alerts.jsonl"
) else (
    cd /d "%~dp0HBMS\java\src\main\java"
    java org/hbms/alerts/AlertApplication.java --server --host 0.0.0.0 --port 5055 --inbox "%~dp0HBMS\integration\inbox\alerts.jsonl"
)
pause
