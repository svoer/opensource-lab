@echo off
rem Qwen 4 sur un petit PC - OPENSOURCE LAB. Double clic.
title Arreter Qwen 4
echo.
echo  Arrete Qwen 4 et libere la carte graphique (pour jouer, par exemple).
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils.ps1" -Quoi arreter
echo.
pause
