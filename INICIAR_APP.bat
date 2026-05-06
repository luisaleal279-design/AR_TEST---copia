@echo off
echo ====================================================
echo      Iniciando FocusAR (Servidor Web Local)
echo ====================================================
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1"
pause
