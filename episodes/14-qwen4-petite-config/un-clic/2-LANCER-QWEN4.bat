@echo off
rem Qwen 4 sur un petit PC - OPENSOURCE LAB. Double clic.
title Lancer Qwen 4
echo.
echo  Lance Qwen 4 sur ta carte graphique.
echo  La toute premiere fois, compte jusqu'a 10 minutes.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils.ps1" -Quoi lancer
echo.
pause
