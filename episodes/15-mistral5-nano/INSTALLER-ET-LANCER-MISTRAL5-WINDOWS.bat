@echo off
rem Mistral 5 Nano (95 milliards de parametres) sur une carte NVIDIA de 12 Go, avec NInfer - OPENSOURCE LAB.
rem Double clic : il installe ce qui manque (moteur 1 Go, modele 61,1 Go), puis lance l'IA et ouvre ton navigateur.
rem Au deuxieme double clic, il ne retelecharge rien : il lance directement.
rem Reglage de la video : une carte, experts du modele en RAM, contexte de 32 768 tokens.
rem Il faut : carte NVIDIA de 12 Go (pilote a jour), 64 Go de RAM, 65 Go libres, Windows 11 (demande par NInfer).
rem Il installe aussi, si besoin, le runtime Visual C++ 2022 de Microsoft (une fenetre demande l'autorisation).
rem Dossier : %USERPROFILE%\mistral5 (autre disque : setx MISTRAL5_DIR D:\mistral5 dans une invite de commandes, puis double clic).
setlocal EnableExtensions
title Mistral 5 Nano - installation et lancement

if defined MISTRAL5_DIR (set "DIR=%MISTRAL5_DIR%") else (set "DIR=%USERPROFILE%\mistral5")
if "%DIR:~-1%"=="\" set "DIR=%DIR:~0,-1%"
rem La carte 0 de nvidia-smi et la carte 0 de CUDA sont alors la meme.
set "CUDA_DEVICE_ORDER=PCI_BUS_ID"
set "PORT=8302"
set "VERSION=2026-12-19.9"
set "MODELE=NemoChonk-Nano-95B-A7B-Preview-MXFP4-ninferall-v4.ninfer"
set "MODELES=%DIR%\modeles"

echo.
echo  Mistral 5 Nano sur ta carte NVIDIA, avec NInfer
echo  Dossier : "%DIR%"
echo.
echo == 1/4 Verification du PC
where curl.exe >nul 2>&1
if errorlevel 1 goto :sans_curl
where nvidia-smi >nul 2>&1
if errorlevel 1 goto :sans_nvidia
if not exist "%DIR%" mkdir "%DIR%"
if not exist "%DIR%" goto :sans_dossier
set "VRAM="
set "ARCHI="
set "RAM="
set "LIBRE="
set "BUILD="
for /f "usebackq tokens=1-5" %%a in (`powershell -NoProfile -Command "$g = ([string](& nvidia-smi --query-gpu=memory.total,compute_cap --format=csv,noheader,nounits -i 0)).Split(','); $r = [math]::Floor((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB); $p = 0; if (Test-Path -LiteralPath $env:MODELES) { foreach ($f in Get-ChildItem -LiteralPath $env:MODELES -File) { $p += $f.Length } }; $l = [math]::Floor(((Get-Item -LiteralPath $env:DIR).PSDrive.Free + $p) / 1GB); $b = [Environment]::OSVersion.Version.Build; Write-Output ($g[0].Trim() + ' ' + $g[1].Trim().Split('.')[0] + ' ' + $r + ' ' + $l + ' ' + $b)"`) do (
  set "VRAM=%%a"
  set "ARCHI=%%b"
  set "RAM=%%c"
  set "LIBRE=%%d"
  set "BUILD=%%e"
)
if not defined BUILD goto :mesure_ratee
echo    Carte 0 : %VRAM% Mio de memoire - RAM : %RAM% Go - libre (avec le deja telecharge) : %LIBRE% Go - Windows build %BUILD%
if %BUILD% LSS 22000 echo    ATTENTION : NInfer demande Windows 11. Sur Windows 10, ca peut ne pas demarrer.
rem RTX 20, 30, 40 et plus anciennes : paquet CUDA 12.9 (celui de la video). RTX 50 : paquet CUDA 13.4.
set "PAQUET=ninfer-windows-x64-cuda12.9-sm60-61-70-75-80-86-89-2a09a2a47c81"
set "PAQUET_SHA256=47314c7e17ab859f6e285839af991a74635daf60de0c65ca26c4825b6b44da79"
if %ARCHI% GEQ 12 set "PAQUET=ninfer-windows-x64-cuda13.4-sm75-80-86-89-120a-2a09a2a47c81"
if %ARCHI% GEQ 12 set "PAQUET_SHA256=72e29bcf4d3d06c0a56d719f3b2d1a1201d4dbb3a9c4feb1e79574b6860a1204"
set "PAQUET_URL=https://github.com/iamwavecut/ninfer-all/releases/download/%VERSION%/%PAQUET%.7z.001"
set "ARCHIVE=%DIR%\%PAQUET%.7z"
set "MOTEUR=%DIR%\%PAQUET%"
if %VRAM% LSS 11500 goto :petite_carte
if %RAM% LSS 60 goto :peu_de_ram
if exist "%MODELES%\%MODELE%" goto :place_ok
if %LIBRE% LSS 65 goto :peu_de_place
:place_ok
echo    OK

echo.
echo == 2/4 Moteur NInfer %VERSION% (1 Go)
powershell -NoProfile -Command "$f = Join-Path $env:SystemRoot 'System32\msvcp140.dll'; $g = Join-Path $env:SystemRoot 'System32\vcruntime140_1.dll'; if ((Test-Path $f) -and (Test-Path $g) -and ((Get-Item $f).VersionInfo.FileMinorPart -ge 40)) { exit 0 } else { exit 1 }"
if not errorlevel 1 goto :vcpp_ok
echo    Installation ou mise a jour du runtime Visual C++ 2022 de Microsoft (accepte la fenetre qui s'ouvre)...
curl.exe -fL --retry 5 -o "%DIR%\vc_redist.x64.exe" "https://aka.ms/vs/17/release/vc_redist.x64.exe"
if errorlevel 1 goto :echec_vcpp
"%DIR%\vc_redist.x64.exe" /install /passive /norestart
powershell -NoProfile -Command "$f = Join-Path $env:SystemRoot 'System32\msvcp140.dll'; $g = Join-Path $env:SystemRoot 'System32\vcruntime140_1.dll'; if ((Test-Path $f) -and (Test-Path $g) -and ((Get-Item $f).VersionInfo.FileMinorPart -ge 40)) { exit 0 } else { exit 1 }"
if errorlevel 1 goto :echec_vcpp
:vcpp_ok
if exist "%MOTEUR%\.installe" goto :moteur_ok
curl.exe -fL --retry 5 -o "%ARCHIVE%" "%PAQUET_URL%"
if errorlevel 1 goto :echec_moteur
echo    Verification de l'empreinte...
powershell -NoProfile -Command "if ((Get-FileHash -Algorithm SHA256 -LiteralPath $env:ARCHIVE).Hash -ne $env:PAQUET_SHA256) { exit 1 }"
if errorlevel 1 goto :moteur_abime
if not exist "%DIR%\7zr.exe" (curl.exe -fL --retry 5 -o "%DIR%\7zr.part" "https://www.7-zip.org/a/7zr.exe" && move /y "%DIR%\7zr.part" "%DIR%\7zr.exe" >nul)
if not exist "%DIR%\7zr.exe" goto :echec_moteur
echo    Decompression...
if exist "%MOTEUR%" rd /s /q "%MOTEUR%"
"%DIR%\7zr.exe" x "%ARCHIVE%" -o"%DIR%" -y >nul
if errorlevel 1 (rd /s /q "%MOTEUR%" 2>nul & goto :echec_moteur)
del "%ARCHIVE%" >nul 2>&1
if not exist "%MOTEUR%\ninfer-serve.exe" goto :echec_moteur
echo ok> "%MOTEUR%\.installe"
:moteur_ok
"%MOTEUR%\ninfer-serve.exe" --version

echo.
echo == 3/4 Modele Mistral 5 Nano (61,1 Go, verifie par son empreinte)
if exist "%MODELES%\%MODELE%" goto :modele_ok
echo    Ca prend du temps : environ 10 minutes a 100 Mo/s, plus d'une heure avec une connexion lente.
echo    Si ca coupe, relance ce fichier : le telechargement reprend ou il s'est arrete.
if not exist "%MODELES%" mkdir "%MODELES%"
set "NINFER_MODEL_DIR=%MODELES%"
call "%MOTEUR%\download-model.bat" nemochonk-nano
if not exist "%MODELES%\%MODELE%" goto :echec_modele
:modele_ok
echo    OK

echo.
echo == 4/4 Lancement (le chargement prend 2 a 6 minutes)
echo    Ton navigateur s'ouvre tout seul quand il est pret : http://127.0.0.1:%PORT%/
echo    Pour une autre appli (Open WebUI, Pi...) : http://127.0.0.1:%PORT%/v1 , modele mistral5-nano
echo    Pour l'arreter : ferme cette fenetre.
echo.
start "" /b powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; for ($i = 0; $i -lt 1800; $i++) { if ($i -gt 30 -and -not (Get-Process ninfer-serve -ErrorAction SilentlyContinue)) { exit }; try { $r = Invoke-WebRequest -UseBasicParsing -TimeoutSec 5 ('http://127.0.0.1:' + $env:PORT + '/health'); if ($r.StatusCode -eq 200) { Start-Process ('http://127.0.0.1:' + $env:PORT + '/'); exit } } catch { }; Start-Sleep -Seconds 1 }"
"%MOTEUR%\ninfer-serve.exe" "%MODELES%\%MODELE%" --host 127.0.0.1 --port %PORT% --model-id mistral5-nano --device 0 --expert-residency host --max-context 32768
echo.
echo  Le serveur s'est arrete. Si c'etait une erreur, le message est juste au-dessus.
pause
exit /b 0

:sans_curl
echo  ARRET : curl.exe manque. Il est livre avec Windows 10 a jour et Windows 11 : fais les mises a jour Windows.
goto :fin
:sans_nvidia
echo  ARRET : nvidia-smi introuvable. Installe le pilote de ta carte NVIDIA : https://www.nvidia.com/fr-fr/drivers/
goto :fin
:sans_dossier
echo  ARRET : impossible de creer le dossier "%DIR%"
goto :fin
:mesure_ratee
echo  ARRET : je n'arrive pas a lire la carte, la RAM ou la place libre. Installe ou mets a jour le pilote NVIDIA : https://www.nvidia.com/fr-fr/drivers/
goto :fin
:petite_carte
echo  ARRET : il faut une carte de 12 Go. La tienne a %VRAM% Mio.
goto :fin
:peu_de_ram
echo  ARRET : il faut 64 Go de RAM, les experts du modele (44,6 Go) restent en memoire vive. Tu as %RAM% Go.
goto :fin
:peu_de_place
echo  ARRET : il faut 65 Go libres dans "%DIR%" (il y en a %LIBRE%, en comptant le deja telecharge).
echo  Autre disque : ouvre une invite de commandes, tape  setx MISTRAL5_DIR D:\mistral5  puis refais un double clic sur ce fichier.
goto :fin
:echec_vcpp
echo  ARRET : le runtime Visual C++ 2022 ne s'est pas installe. Installe-le a la main : https://aka.ms/vs/17/release/vc_redist.x64.exe
goto :fin
:echec_moteur
echo  ARRET : le telechargement ou la decompression du moteur a echoue. Verifie ta connexion et relance ce fichier.
goto :fin
:moteur_abime
del "%ARCHIVE%" >nul 2>&1
echo  ARRET : le moteur telecharge est abime. Relance ce fichier pour le retelecharger.
goto :fin
:echec_modele
echo  ARRET : le modele n'est pas arrive. Relance ce fichier : le telechargement reprend ou il s'est arrete.
goto :fin
:fin
echo.
pause
exit /b 1
