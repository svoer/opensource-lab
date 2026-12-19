@echo off
rem Qwen 4 sur un petit PC - OPENSOURCE LAB. Double clic.
title Installer Pi
echo.
echo  Installe Pi, un agent qui code avec Qwen 4,
echo  et le branche tout seul sur ton modele.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils.ps1" -Quoi pi
echo.
pause
