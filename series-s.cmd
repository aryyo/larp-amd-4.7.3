@echo off
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0bin\launch2.ps1" -SeriesS %*
pause
