@echo off
rem Qwen 4 sur une carte graphique de 8 Go - OPENSOURCE LAB. Double clic : rien d'autre a faire.
rem Reglage mesure le 19/12/2026 sur RTX 2060 SUPER 8 Go + 16 Go de RAM : 38 a 43 tokens/s en discussion, 48 sur du code.
title Qwen 4 - carte 8 Go
echo.
echo  Qwen 4 pour une carte graphique de 8 Go (16 Go de RAM au moins)
echo  - telecharge llama.cpp et le modele (24,5 Go, a mettre sur un SSD)
echo  - pose le reglage mesure : cache d'experts de 3500 Mo, contexte 49152, MTP
echo  - cree la commande qwen4
echo.
echo  Ca demarre dans 10 secondes. Ferme cette fenetre pour annuler.
timeout /t 10 /nobreak >nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0qwen4-petit-pc.ps1" -Profil iq2-8go -Oui -SansPi %*
echo.
pause
