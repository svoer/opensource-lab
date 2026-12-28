@echo off
rem OPENSOURCE LAB - double clic, rien a taper.
title 2-LANCER-QWEN4
echo.
echo  Lance Qwen 4 (apres chaque redemarrage du PC)
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0strata-qwen4.ps1" -Quoi lancer %*
echo.
pause
