@echo off
rem OPENSOURCE LAB - double clic, rien a taper.
title 1-INSTALLER-QWEN4
echo.
echo  Qwen 4 avec Strata et le MTP : regle tout seul selon ta memoire
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0strata-qwen4.ps1" -Quoi installer %*
echo.
pause
