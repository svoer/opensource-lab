@echo off
rem OPENSOURCE LAB - installation guidee de ComfyUI, Nexus H3 et du flux du tuto.
rem Double-clique sur ce fichier. Une fenetre bleue te pose les questions une par une.
title Installation de Nexus H3
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0outils\installer.ps1" %*
echo.
pause
