@echo off
rem Qwen 4 sur un petit PC - OPENSOURCE LAB. Double clic.
title Coder avec Pi
echo.
echo  Lance Qwen 4 puis Pi, dans Documents\projets-qwen4.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils.ps1" -Quoi coder-pi
echo.
pause
