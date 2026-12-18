@echo off
title Campus SOS Server
echo Starting Campus SOS...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0server.ps1" -Port 8787 -OpenBrowser
pause
