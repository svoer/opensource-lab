@echo off
rem Dory 2.0 4B (NVIDIA) en un clic sur une carte NVIDIA, sous Windows - OPENSOURCE LAB.
rem Double clic : il installe ce qui manque (moteur, puis modele de 4,4 Go), lance l'IA et ouvre ton navigateur.
rem Au deuxieme double clic, il ne retelecharge rien : il lance directement.
rem Il faut : Windows 10 ou 11, une carte NVIDIA avec 5,4 Go de memoire libre, 8 Go sur le disque.
rem Reglages facultatifs, a taper dans une invite de commandes avant de refaire un double clic :
rem   setx DORY_DIR D:\dory       autre dossier (sinon %USERPROFILE%\dory)
rem   setx DORY_PASSAGES 4        1, 2, 3 ou 4 passages (sinon 2, le reglage principal de la video)
rem   setx DORY_CTX 32768         taille du contexte (sinon choisie selon la memoire libre)
rem   setx DORY_GPU 1             autre carte (sinon la carte 0 de nvidia-smi)
rem   setx DORY_PORT 8313         autre port (sinon 8312)
setlocal EnableExtensions
title Dory 2.0 4B - installation et lancement

if defined DORY_DIR (set "DIR=%DORY_DIR%") else (set "DIR=%USERPROFILE%\dory")
if "%DIR:~-1%"=="\" set "DIR=%DIR:~0,-1%"
if defined DORY_PORT (set "PORT=%DORY_PORT%") else (set "PORT=8312")
if defined DORY_GPU (set "GPU=%DORY_GPU%") else (set "GPU=0")
if defined DORY_PASSAGES (set "PASSAGES=%DORY_PASSAGES%") else (set "PASSAGES=2")
set "CUDA_DEVICE_ORDER=PCI_BUS_ID"
set "CUDA_VISIBLE_DEVICES=%GPU%"
set "VERSION=dory-moteur-1"
set "RELEASE=https://github.com/svoer/opensource-lab/releases/download/%VERSION%"
set "MOTEUR=%DIR%\%VERSION%"
set "PAQUET_SHA=828e744466e6d465c39d6209ca250c83741c533172bfddc92c063faa4dd3a8c5"
set "CUDART=https://developer.download.nvidia.com/compute/cuda/redist/cuda_cudart/windows-x86_64/cuda_cudart-windows-x86_64-12.4.127-archive.zip"
set "CUDART_SHA=6a1c32e68ee1a95ca17334691ff9ad1ffe7f352c24a083d55e4c96b8063b2bcb"
set "CUBLAS=https://developer.download.nvidia.com/compute/cuda/redist/libcublas/windows-x86_64/libcublas-windows-x86_64-12.4.5.8-archive.zip"
set "CUBLAS_SHA=698140f12da055a3709eee2e022fcfe7bc8edf31f30115e3f7a5c877a9491de5"
set "MODELE=NVIDIA-Nemotron-Labs-Dory2.0-4B-Q8_K_XL.gguf"
set "MODELE_URL=https://huggingface.co/maternion/Nemotron-Labs-Dory2.0-4B-GGUF/resolve/main/%MODELE%"
set "MODELE_SHA=c69ed92da3128cf3e72c180636a3531ed8c50d0f522e1a0f6ecbf7c3e5ff3910"

echo.
echo  Dory 2.0 4B sur ta carte NVIDIA
echo  Dossier : "%DIR%"
echo.
echo == 1/4 Verification du PC
where curl.exe >nul 2>&1
if errorlevel 1 goto :sans_curl
where nvidia-smi >nul 2>&1
if errorlevel 1 goto :sans_nvidia
for %%p in (1 2 3 4) do if "%PASSAGES%"=="%%p" goto :passages_ok
goto :mauvais_passages
:passages_ok
if not exist "%DIR%" mkdir "%DIR%"
if not exist "%DIR%" goto :sans_dossier
set "PLACE="
for /f "usebackq tokens=1-4" %%a in (`powershell -NoProfile -Command "$g = ([string](& nvidia-smi --query-gpu=memory.total,memory.free,driver_version --format=csv,noheader,nounits -i $env:GPU)).Split(','); $l = [math]::Floor((Get-Item -LiteralPath $env:DIR).PSDrive.Free / 1GB); Write-Output ($g[0].Trim() + ' ' + $g[1].Trim() + ' ' + $g[2].Trim().Split('.')[0] + ' ' + $l)" 2^>nul`) do (
  set "TOTAL=%%a"
  set "LIBRE=%%b"
  set "PILOTE=%%c"
  set "PLACE=%%d"
)
if not defined PLACE goto :mesure_ratee
echo    Carte %GPU% : %LIBRE% Mio libres sur %TOTAL%, pilote %PILOTE%. Disque : %PLACE% Go libres.
if %PILOTE% LSS 528 goto :vieux_pilote
rem Memoire mesuree avec 131 072 tokens et 2 passages : 7 290 Mio.
if defined DORY_CTX (set "CTX=%DORY_CTX%" & goto :ctx_ok)
if %LIBRE% LSS 5400 goto :peu_de_memoire
set "CTX=16384"
if %LIBRE% GEQ 5800 set "CTX=32768"
if %LIBRE% GEQ 6400 set "CTX=65536"
if %LIBRE% GEQ 7600 set "CTX=131072"
:ctx_ok
if exist "%DIR%\%MODELE%" goto :place_ok
if %PLACE% LSS 8 goto :peu_de_place
:place_ok
echo    Reglage retenu : %PASSAGES% passage(s), contexte de %CTX% tokens
if /i "%~1"=="--verifier" exit /b 0

echo.
echo == 2/4 Moteur (llama.cpp avec Dory 2.0)
if exist "%MOTEUR%\.installe" goto :moteur_ok
if exist "%MOTEUR%" rd /s /q "%MOTEUR%"
mkdir "%MOTEUR%"
call :prendre "%RELEASE%/dory-moteur-windows-cuda.zip" "%DIR%\moteur.zip" %PAQUET_SHA%
if errorlevel 1 goto :fin
echo    Bibliotheques CUDA de NVIDIA
call :prendre "%CUDART%" "%DIR%\cudart.zip" %CUDART_SHA%
if errorlevel 1 goto :fin
call :prendre "%CUBLAS%" "%DIR%\cublas.zip" %CUBLAS_SHA%
if errorlevel 1 goto :fin
echo    Decompression...
powershell -NoProfile -Command "$ErrorActionPreference = 'Stop'; Add-Type -AssemblyName System.IO.Compression.FileSystem; foreach ($n in 'moteur','cudart','cublas') { $z = [IO.Compression.ZipFile]::OpenRead((Join-Path $env:DIR ($n + '.zip'))); foreach ($e in $z.Entries) { if ($e.Name -and ($n -eq 'moteur' -or $e.Name -match '^(cudart64|cublas64|cublasLt64)_\d+\.dll$')) { [IO.Compression.ZipFileExtensions]::ExtractToFile($e, (Join-Path $env:MOTEUR $e.Name), $true) } }; $z.Dispose() }"
if errorlevel 1 goto :echec_moteur
"%MOTEUR%\llama-server.exe" --version >nul 2>&1
if errorlevel 1 goto :echec_moteur
del "%DIR%\moteur.zip" "%DIR%\cudart.zip" "%DIR%\cublas.zip" >nul 2>&1
echo ok> "%MOTEUR%\.installe"
:moteur_ok
echo    OK

echo.
echo == 3/4 Modele Dory 2.0 4B en Q8 (4,4 Go)
call :prendre "%MODELE_URL%" "%DIR%\%MODELE%" %MODELE_SHA%
if errorlevel 1 goto :fin
echo    OK

echo.
echo == 4/4 Lancement
curl.exe -s -o nul --max-time 2 "http://127.0.0.1:%PORT%/"
if not errorlevel 1 goto :port_pris
echo    Ton navigateur s'ouvre tout seul quand Dory est pret : http://127.0.0.1:%PORT%/
echo    Le tout premier lancement peut prendre plusieurs minutes sur une carte RTX 50.
echo    Pour un outil de code (Pi, opencode, Open WebUI) : http://127.0.0.1:%PORT%/v1 , modele dory2
echo    Pour l'arreter : ferme cette fenetre.
echo.
if not defined DORY_SANS_NAVIGATEUR start "" /b powershell -NoProfile -Command "$ProgressPreference = 'SilentlyContinue'; for ($i = 0; $i -lt 600; $i++) { try { $r = Invoke-WebRequest -UseBasicParsing -TimeoutSec 5 ('http://127.0.0.1:' + $env:PORT + '/health'); if ($r.StatusCode -eq 200) { Start-Process ('http://127.0.0.1:' + $env:PORT + '/'); exit } } catch { }; Start-Sleep -Seconds 1 }"
"%MOTEUR%\llama-server.exe" -m "%DIR%\%MODELE%" --alias dory2 --host 127.0.0.1 --port %PORT% -ngl 999 -c %CTX% -np 1 -b 512 -ub 512 -fa on --fit off --no-context-shift --jinja --reasoning on --reasoning-budget 0 --temp 0.6 --top-p 0.95 --top-k 0 --min-p 0 --spec-type ngram-mod --override-kv "dory2.num_loops=int:%PASSAGES%,dory2.recurrent_kv_cache_mode=str:last_loop"
echo.
echo  Dory s'est arrete. Si c'etait une erreur, le message est juste au-dessus.
echo  Memoire de la carte insuffisante ? Ferme les jeux et les autres IA, ou tape  setx DORY_CTX 16384  dans une invite de commandes.
goto :fin

rem Adresse, fichier, empreinte : reprend apres une coupure, verifie, puis donne son vrai nom au fichier.
:prendre
if exist "%~2" exit /b 0
set "FICHIER=%~2.part"
set "ATTENDU=%~3"
curl.exe -fL --retry 5 -C - -o "%~2.part" "%~1"
set "RATE=%errorlevel%"
echo    Verification de l'empreinte...
powershell -NoProfile -Command "if ((Get-FileHash -Algorithm SHA256 -LiteralPath $env:FICHIER -ErrorAction SilentlyContinue).Hash -ne $env:ATTENDU) { exit 1 }"
if not errorlevel 1 goto :recu
if not "%RATE%"=="0" (
  echo  ARRET : telechargement coupe. Refais un double clic : il reprend ou il s'est arrete.
  exit /b 1
)
del "%~2.part" >nul 2>&1
echo  ARRET : le fichier recu est abime. Refais un double clic pour le retelecharger.
exit /b 1
:recu
move /y "%~2.part" "%~2" >nul
exit /b 0

:sans_curl
echo  ARRET : curl.exe manque. Il est livre avec Windows 10 a jour et Windows 11 : fais les mises a jour Windows.
goto :fin
:sans_nvidia
echo  ARRET : nvidia-smi introuvable. Installe le pilote de ta carte NVIDIA : https://www.nvidia.com/fr-fr/drivers/
goto :fin
:mauvais_passages
echo  ARRET : DORY_PASSAGES doit valoir 1, 2, 3 ou 4.
goto :fin
:sans_dossier
echo  ARRET : impossible de creer le dossier "%DIR%"
goto :fin
:mesure_ratee
echo  ARRET : je n'arrive pas a lire la carte %GPU% ou la place libre. Mets a jour le pilote NVIDIA : https://www.nvidia.com/fr-fr/drivers/
goto :fin
:vieux_pilote
echo  ARRET : pilote NVIDIA %PILOTE% trop ancien, il faut 528 ou plus : https://www.nvidia.com/fr-fr/drivers/
goto :fin
:peu_de_memoire
echo  ARRET : il reste %LIBRE% Mio libres sur la carte, il en faut 5 400. Ferme les jeux et les autres IA, puis relance.
goto :fin
:peu_de_place
echo  ARRET : il faut 8 Go libres dans "%DIR%", il y en a %PLACE%.
echo  Autre disque : ouvre une invite de commandes, tape  setx DORY_DIR D:\dory  puis refais un double clic sur ce fichier.
goto :fin
:echec_moteur
echo  ARRET : le moteur ne s'est pas installe ou ne demarre pas sur ce PC. Refais un double clic sur ce fichier.
goto :fin
:port_pris
echo  ARRET : le port %PORT% est deja pris. Dory tourne peut-etre deja : http://127.0.0.1:%PORT%/
echo  Autre port : ouvre une invite de commandes, tape  setx DORY_PORT 8313  puis refais un double clic.
goto :fin
:fin
echo.
pause
exit /b 1
