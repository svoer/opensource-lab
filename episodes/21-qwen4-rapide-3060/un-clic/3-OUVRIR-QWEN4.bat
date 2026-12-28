@echo off
rem OPENSOURCE LAB - double clic, rien a taper.
title 3-OUVRIR-QWEN4
echo.
echo  Lance Qwen 4 si besoin et ouvre sa page dans ton navigateur
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0strata-qwen4.ps1" -Quoi ouvrir %*
echo.
pause
