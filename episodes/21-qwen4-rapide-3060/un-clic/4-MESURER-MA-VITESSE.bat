@echo off
rem OPENSOURCE LAB - double clic, rien a taper.
title 4-MESURER-MA-VITESSE
echo.
echo  Mesure tes tokens par seconde
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0strata-qwen4.ps1" -Quoi vitesse %*
echo.
pause
