# Qwen 4 35B A3B en local sur Windows, en une commande · OPENSOURCE LAB (04/12/2026)
#
# Ce que fait ce script, dans l'ordre (le même travail que qwen4.sh sous Linux) :
#   1. regarde ta carte NVIDIA, ta mémoire vive et ton disque ;
#   2. télécharge llama.cpp (binaire officiel Windows, version épinglée) dans %USERPROFILE%\qwen4 ;
#   3. télécharge le modèle Qwen4-35B-A3B en 4 bits (Unsloth, UD-IQ4_XS, 32 Go) et vérifie ses empreintes SHA-256 ;
#   4. choisit les réglages d'après ta mémoire vidéo libre ;
#   5. écrit lancer.cmd et la commande qwen4 (demarrer, arreter, etat, vitesse, demos, consignes) ;
#   6. télécharge les démos de la vidéo et leurs consignes, puis démarre Qwen 4 sur http://127.0.0.1:8080.
#
# Il n'écrit que dans %USERPROFILE%\qwen4, ne demande pas les droits administrateur et n'ouvre rien sur le réseau.
# La règle de calcul des réglages a été mesurée sous Linux (RTX 3060 12 Go).
#
# Usage, dans PowerShell :
#   irm https://raw.githubusercontent.com/svoer/opensource-lab/main/episodes/05-qwen4-en-1-clic/qwen4.ps1 | iex
#   ou : powershell -ExecutionPolicy Bypass -File qwen4.ps1 [-SansDemarrer]
#   Variables : $env:QWEN4_DIR, $env:QWEN4_CTX, $env:QWEN4_PORT, $env:QWEN4_GPU
param([switch]$SansDemarrer)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'

$DIR   = if ($env:QWEN4_DIR)  { $env:QWEN4_DIR }  else { Join-Path $env:USERPROFILE 'qwen4' }
$PORT  = if ($env:QWEN4_PORT) { $env:QWEN4_PORT } else { '8080' }
$BUILD = 'b12977'
$GH    = "https://github.com/ggml-org/llama.cpp/releases/download/$BUILD"
$HF    = 'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main/UD-IQ4_XS'
$F1 = 'Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf'   # le modèle
$F2 = 'Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf'   # la table engram, lue sur le disque
$S1 = '513d029c8c267ee07c9d6742dd9958629bb73d4046604524ce3a6734b813120c'
$S2 = '419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4'
$T1 = 20516282464
$T2 = 11520258240

function Dire($m) { Write-Host '==> ' -ForegroundColor Green -NoNewline; Write-Host $m }
function Arret($m) { Write-Host "Arrêt : $m" -ForegroundColor Red; throw $m }
function Taille($p) { if (Test-Path $p) { (Get-Item $p).Length } else { 0 } }
function Libre() { $r = (Resolve-Path $DIR).Path; [int]((Get-PSDrive ($r.Substring(0, 1))).Free / 1GB) }

# 1. La machine -------------------------------------------------------------------------------------------------
foreach ($c in 'curl.exe', 'nvidia-smi.exe') { if (-not (Get-Command $c -ErrorAction SilentlyContinue)) { Arret "il manque la commande $c (carte NVIDIA et Windows 10 ou 11 demandés)." } }
$cartes = & nvidia-smi.exe --query-gpu=index,memory.total --format=csv,noheader,nounits | ForEach-Object { $a = $_ -split ','; [pscustomobject]@{ i = $a[0].Trim(); m = [int]$a[1] } }
$GPU   = if ($env:QWEN4_GPU) { $env:QWEN4_GPU } else { ($cartes | Sort-Object m -Descending | Select-Object -First 1).i }
$NOM   = (& nvidia-smi.exe --query-gpu=name --format=csv,noheader -i $GPU).Trim()
$LIBRE = [int](& nvidia-smi.exe --query-gpu=memory.free --format=csv,noheader,nounits -i $GPU)
$RAM   = [int]((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
New-Item -ItemType Directory -Force -Path "$DIR\modele", "$DIR\telechargements" | Out-Null
Dire "Carte : $NOM, $LIBRE Mio libres. Mémoire vive : $RAM Go. Disque libre : $(Libre) Go."
if ($RAM -lt 30) { Write-Host '    Attention : moins de 32 Go de mémoire vive. Le modèle (20,5 Go) se partage entre la carte et la mémoire vive ; ça peut être lent.' }

# 2. llama.cpp ---------------------------------------------------------------------------------------------------
$LLAMA = "$DIR\llama-$BUILD"; $BIN = "$LLAMA\llama-server.exe"
if (-not (Test-Path $BIN)) {
  Dire "Téléchargement de llama.cpp $BUILD (binaire officiel Windows, environ 770 Mo)"
  foreach ($a in "llama-$BUILD-bin-win-cuda-12.4-x64.zip", 'cudart-llama-bin-win-cuda-12.4-x64.zip') {
    & curl.exe -fL --retry 5 -C - -o "$DIR\telechargements\$a" "$GH/$a"
    if ($LASTEXITCODE -ne 0) { Arret "le téléchargement de $a a échoué ; relance le script, il reprend où il en était." }
    Expand-Archive -Force -Path "$DIR\telechargements\$a" -DestinationPath $LLAMA
  }
  if (-not (Test-Path $BIN)) { $t = Get-ChildItem $LLAMA -Recurse -Filter llama-server.exe | Select-Object -First 1; if ($t) { $LLAMA = $t.DirectoryName; $BIN = $t.FullName } else { Arret 'llama-server.exe est introuvable dans l''archive.' } }
}

# 3. Le modèle ---------------------------------------------------------------------------------------------------
function Telecharger($nom, [long]$taille, $empreinte) {
  $f = "$DIR\modele\$nom"
  if ((Taille $f) -eq $taille) { Dire "$nom est déjà là" } else {
    $besoin = [int]($taille / 1e9) * 2 + 2
    if ((Libre) -lt $besoin) { Arret "pas assez de place : il faut environ $besoin Go libres pour $nom." }
    Dire "Téléchargement de $nom ($([int]($taille / 1e9)) Go, 8 flux en parallèle)"
    [long]$C = 1000000000; $n = [int][math]::Ceiling($taille / $C); $plages = @()
    for ($i = 0; $i -lt $n; $i++) { [long]$a = $i * $C; [long]$b = [math]::Min($a + $C - 1, $taille - 1); $plages += , @(('{0}.part{1:d3}' -f $f, $i), $a, $b) }
    for ($tour = 1; $tour -le 40; $tour++) {
      $reste = @($plages | Where-Object { (Taille $_[0]) -ne ($_[2] - $_[1] + 1) })
      if (-not $reste.Count) { break }
      Write-Host ("    {0} morceaux sur {1} à finir" -f $reste.Count, $n)
      $lot = @()
      foreach ($p in $reste) {
        if ((Taille $p[0]) -gt ($p[2] - $p[1] + 1)) { Remove-Item $p[0] }
        # un flux qui tombe sous 3 Mo/s pendant 20 s est coupé et repris au tour suivant (curl reprend le morceau avec -C -)
        $ici = [long]$p[1] + (Taille $p[0])
        $lot += Start-Process -FilePath curl.exe -WindowStyle Hidden -PassThru -ArgumentList @('-fsL', '--speed-limit', '3000000', '--speed-time', '20', '-r', "$ici-$($p[2])", '-o', "`"$($p[0]).suite`"", "$HF/$nom")
        while (@($lot | Where-Object { -not $_.HasExited }).Count -ge 8) { Start-Sleep -Milliseconds 500 }
      }
      $lot | ForEach-Object { $_.WaitForExit() }
      foreach ($p in $reste) { if (Test-Path "$($p[0]).suite") { cmd /c "type `"$($p[0]).suite`" >> `"$($p[0])`"" | Out-Null; Remove-Item "$($p[0]).suite" } }
    }
    if (@($plages | Where-Object { (Taille $_[0]) -ne ($_[2] - $_[1] + 1) }).Count) { Arret "le téléchargement de $nom a échoué ; relance le script, il reprend où il en était." }
    $sortie = [IO.File]::Create("$f.tmp")
    try { foreach ($p in $plages) { $e = [IO.File]::OpenRead($p[0]); try { $e.CopyTo($sortie, 4MB) } finally { $e.Close() } } } finally { $sortie.Close() }
    Move-Item -Force "$f.tmp" $f; $plages | ForEach-Object { Remove-Item $_[0] }
  }
  if (-not (Test-Path "$f.ok")) {
    Dire "Contrôle de l'empreinte SHA-256 de $nom"
    if ((Get-FileHash $f -Algorithm SHA256).Hash.ToLower() -ne $empreinte) { Arret "$nom n'a pas la bonne empreinte : supprime-le et relance." }
    New-Item -ItemType File "$f.ok" | Out-Null
  }
}
Telecharger $F1 $T1 $S1
Telecharger $F2 $T2 $S2

# 4. Les réglages ------------------------------------------------------------------------------------------------
# Mesuré sur RTX 3060 12 Go : hors cache d'experts, le modèle occupe environ 3,3 Go de carte à 32 768 tokens de
# contexte et 5,8 Go à 131 072. Tout ce qui reste (moins 700 Mio de marge) va au cache d'experts.
$CTX = if ($env:QWEN4_CTX) { [int]$env:QWEN4_CTX } elseif ($LIBRE -ge 9500) { 131072 } else { 32768 }
$SOCLE = if ($CTX -gt 32768) { 5800 } else { 3300 }
if ($LIBRE -ge 23500) { $REGLAGE = ''; $RESUME = 'tout le modèle sur la carte' } else {
  $CACHE = [math]::Max(0, $LIBRE - $SOCLE - 700)
  $REGLAGE = '--n-gpu-layers 99 --cpu-moe'; $RESUME = 'experts en mémoire vive'
  if ($CACHE -ge 500) { $REGLAGE += " --moe-cache-mib $CACHE"; $RESUME += ", cache d'experts de $CACHE Mio sur la carte" }
}
Dire "Réglages : contexte $CTX tokens, $RESUME."

# 5. Le lanceur et la commande qwen4 -----------------------------------------------------------------------------
@"
@echo off
rem Ecrit par qwen4.ps1 le $(Get-Date -Format 'dd/MM/yyyy') pour : $NOM ($LIBRE Mio libres). Relance qwen4.ps1 pour recalculer.
set CUDA_VISIBLE_DEVICES=$GPU
"$BIN" --host 127.0.0.1 --port $PORT --alias qwen4-35b-a3b -m "$DIR\modele\$F1" --jinja --parallel 1 --load-mode mmap --lazy-mode on --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0.0 --ctx-size $CTX $REGLAGE %*
"@ | Set-Content -Encoding ASCII "$DIR\lancer.cmd"

@'
# Commande de tous les jours, écrite par qwen4.ps1. Usage : qwen4 demarrer | arreter | etat | vitesse | demos | consignes
param([string]$quoi = 'etat')
$D = $PSScriptRoot; $PORT = '__PORT__'; $ProgressPreference = 'SilentlyContinue'
function EnMarche { try { (Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 "http://127.0.0.1:$PORT/health").StatusCode -eq 200 } catch { $false } }
switch ($quoi) {
  'demarrer' {
    if (EnMarche) { "Qwen 4 tourne déjà : http://127.0.0.1:$PORT"; break }
    $p = Start-Process -FilePath cmd.exe -ArgumentList '/c', "`"$D\lancer.cmd`" > `"$D\serveur.log`" 2>&1" -WindowStyle Hidden -PassThru
    Write-Host 'Chargement' -NoNewline
    foreach ($i in 1..150) { if (EnMarche) { break }; Write-Host '.' -NoNewline; Start-Sleep 2 }; Write-Host ''
    if (EnMarche) { "Qwen 4 est prêt : http://127.0.0.1:$PORT"; Start-Process "http://127.0.0.1:$PORT" } else { 'Il ne démarre pas. Les dernières lignes du journal :'; Get-Content "$D\serveur.log" -Tail 5 }
  }
  'arreter'  { Get-CimInstance Win32_Process -Filter "Name='llama-server.exe'" | Where-Object { $_.CommandLine -like "*--port $PORT*" } | ForEach-Object { Stop-Process -Id $_.ProcessId -Force }; 'Qwen 4 est arrêté.' }
  'etat'     { if (EnMarche) { "Qwen 4 tourne : http://127.0.0.1:$PORT" } else { 'Qwen 4 est arrêté (qwen4 demarrer).' }; nvidia-smi.exe --query-gpu=name,memory.used,memory.total --format=csv,noheader }
  'vitesse'  {
    if (-not (EnMarche)) { 'Lance d''abord : qwen4 demarrer'; break }
    $corps = '{"messages":[{"role":"user","content":"Ecris en Python une fonction qui trie une liste par insertion, puis explique-la."}],"max_tokens":600}'
    $r = Invoke-RestMethod -TimeoutSec 180 -Method Post -ContentType 'application/json' -Body $corps "http://127.0.0.1:$PORT/v1/chat/completions"
    '{0:n1} tokens par seconde sur {1} tokens' -f $r.timings.predicted_per_second, $r.usage.completion_tokens
  }
  'demos'    { Get-ChildItem "$D\demos" -Directory -ErrorAction SilentlyContinue | ForEach-Object { '  ' + $_.FullName }; "Pour en ouvrir une : start $D\demos\vaisseau\index.html" }
  'consignes' { Get-ChildItem "$D\consignes\*.txt" -ErrorAction SilentlyContinue | ForEach-Object { '  ' + $_.FullName }; 'Ce sont les consignes exactes données à Qwen 4 dans la vidéo : redonne-les au tien et compare.' }
  default    { 'Usage : qwen4 demarrer | arreter | etat | vitesse | demos | consignes' }
}
'@.Replace('__PORT__', $PORT) | Set-Content -Encoding UTF8 "$DIR\qwen4.ps1"
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0qwen4.ps1`" %*" | Set-Content -Encoding ASCII "$DIR\qwen4.cmd"
$QW = "$DIR\qwen4.cmd"

# 6. Les démos de la vidéo ---------------------------------------------------------------------------------------
$BRUT = if ($env:QWEN4_DEMOS) { $env:QWEN4_DEMOS } else { 'https://raw.githubusercontent.com/svoer/opensource-lab/main/episodes/05-qwen4-en-1-clic' }
& curl.exe -fsL -m 20 -o "$DIR\telechargements\fichiers.txt" "$BRUT/fichiers.txt"
if ($LASTEXITCODE -eq 0) {
  Dire 'Téléchargement des démos de la vidéo et de leurs consignes (ce que Qwen 4 a codé, tel quel)'
  foreach ($f in Get-Content "$DIR\telechargements\fichiers.txt") {
    if (-not $f) { continue }
    $cible = Join-Path $DIR ($f -replace '/', '\'); New-Item -ItemType Directory -Force -Path (Split-Path $cible) | Out-Null
    & curl.exe -fsL -m 60 -o $cible "$BRUT/$f"; if ($LASTEXITCODE -ne 0) { "    non trouvé : $f" }
  }
} else { Write-Host '    Les démos de la vidéo ne sont pas joignables pour l''instant : le reste fonctionne sans elles.' }

Dire "Tout est en place dans $DIR :"
@"
    le moteur llama.cpp $BUILD · le modèle Qwen 4 vérifié · tes réglages · l'interface de discussion
    $QW demarrer    lance Qwen 4 en arrière-plan, puis ouvre http://127.0.0.1:$PORT
    $QW vitesse     mesure tes tokens par seconde
    $QW demos       les démos de la vidéo, à ouvrir dans ton navigateur
    $QW consignes   les consignes exactes données à Qwen 4
    $QW arreter     rend la carte graphique
    Pour un agent de code : adresse http://127.0.0.1:$PORT/v1 (format OpenAI), modèle qwen4-35b-a3b
"@
if (-not $SansDemarrer) { & $QW demarrer }
