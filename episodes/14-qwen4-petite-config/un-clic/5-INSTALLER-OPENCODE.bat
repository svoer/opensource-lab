@echo off
rem Qwen 4 sur un petit PC - OPENSOURCE LAB. Double clic.
title Installer OpenCode
echo.
echo  Installe OpenCode, un autre agent de code,
echo  et le branche tout seul sur ton modele.
echo.
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils.ps1" -Quoi opencode
echo.
pause
