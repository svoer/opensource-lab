@echo off
rem OPENSOURCE LAB - double clic, rien a taper.
title 5-ARRETER-QWEN4
echo.
echo  Arrete Qwen 4 et libere la carte graphique
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0strata-qwen4.ps1" -Quoi arreter %*
echo.
pause
