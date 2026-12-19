@echo off
rem Qwen 4 sur un petit PC - OPENSOURCE LAB. Double clic.
title Discuter avec Qwen 4
echo.
echo  Lance Qwen 4 si besoin, puis ouvre la page de discussion
echo  dans ton navigateur (comme ChatGPT, mais chez toi).
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils.ps1" -Quoi discussion
echo.
pause
