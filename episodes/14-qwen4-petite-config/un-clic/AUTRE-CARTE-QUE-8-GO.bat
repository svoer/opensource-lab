@echo off
rem Qwen 4 sur un petit PC - OPENSOURCE LAB. Pour une carte qui n'a PAS 8 Go : le script choisit seul le reglage (4, 6 ou 12 Go).
title Qwen 4 sur un petit PC
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0qwen4-petit-pc.ps1" %*
echo.
pause
