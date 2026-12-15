# Une IA chez toi, en une commande, pour Windows 10 et 11 · OPENSOURCE LAB (14/12/2026)
#
# Le même travail que mon-ia.sh : il regarde ta machine, choisit le modèle qui va avec (LFM3, MiniCPM5 ou Qwen 4),
# télécharge le moteur llama.cpp officiel et le modèle, vérifie leurs empreintes SHA-256, puis ouvre la discussion.
# Tout va dans %USERPROFILE%\mon-ia. Pas de droits administrateur, rien d'ouvert sur le réseau.
#
# Usage, dans PowerShell :  .\mon-ia.ps1          ou  .\mon-ia.ps1 -Voir   (dit seulement quel modèle il prendrait)
#   Variables : $env:IA_MODELE (lfm3, minicpm5, qwen4), $env:IA_DIR, $env:IA_PORT, $env:IA_GPU
param([switch]$Voir)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$DIR = if ($env:IA_DIR) { $env:IA_DIR } else { Join-Path $env:USERPROFILE 'mon-ia' }
$PORT = if ($env:IA_PORT) { $env:IA_PORT } else { '8080' }
$BUILD = 'b12977'; $GH = "https://github.com/ggml-org/llama.cpp/releases/download/$BUILD"
function Dire($m) { Write-Host '==> ' -ForegroundColor Cyan -NoNewline; Write-Host $m }
function Arret($m) { Write-Host "Arrêt : $m" -ForegroundColor Red; throw $m }
function Empreinte($f) { (Get-FileHash $f -Algorithm SHA256).Hash.ToLower() }
if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) { Arret 'il manque curl.exe (présent dans Windows 10 et 11).' }

# 1. La machine
if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') { Arret 'ce script est fait pour un processeur Intel ou AMD 64 bits.' }
$RAM = [int][math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
$SYS = 'cpu'; $GPU = ''; $LIBRE = 0; $TOTAL = 0; $MACHINE = "PC sans carte NVIDIA, $RAM Go de mémoire"
if (Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue) {
  $env:CUDA_DEVICE_ORDER = 'PCI_BUS_ID'
  $cartes = @(& nvidia-smi.exe --query-gpu=index,memory.total,memory.free,name --format=csv,noheader,nounits | ForEach-Object { $a = $_ -split ',\s*'; [pscustomobject]@{ i = $a[0]; t = [int]$a[1]; l = [int]$a[2]; n = $a[3] } })
  if ($cartes.Count) {
    $c = if ($env:IA_GPU) { $cartes | Where-Object { $_.i -eq $env:IA_GPU } | Select-Object -First 1 } else { $cartes | Sort-Object t -Descending | Select-Object -First 1 }
    $SYS = 'nvidia'; $GPU = $c.i; $LIBRE = $c.l; $TOTAL = $c.t; $MACHINE = "$($c.n), $LIBRE Mio libres, $RAM Go de mémoire vive"
  }
}

# 2. Le modèle qui va avec (Windows garde une partie de la carte pour l'écran : seuil un peu plus bas que sous Linux)
$M = $env:IA_MODELE
# 15/12/2026 : Qwen 4 mesuré avec 16 Go de mémoire vive sur une carte de 8 Go (RTX 2060 Super) et de 12 Go (RTX 3060)
if (-not $M) { $M = 'lfm3'; if ($LIBRE -ge 7000 -and $RAM -ge 16) { $M = 'qwen4' } elseif ($LIBRE -ge 10500) { $M = 'minicpm5' } }
$MODELES = @{
  lfm3 = @{ nom = 'LFM3 1.7B'; poids = 1; hf = 'https://huggingface.co/LiquidAI/LFM3-1.7B-GGUF/resolve/cd0c74c575b5c416f3011b5b4c298077f26ca8c2'
    fichiers = @(, @('LFM3-1.7B-Q4_K_M.gguf', 1099627808, '3793e1e6e2266919d6e015287221b41100175a98eddaba92e111aed3b05c93c4'))
    opt = '--ctx-size 32768 --temp 0.1 --top-k 50 --repeat-penalty 1.1 --logit-bias 124902-100' }
  minicpm5 = @{ nom = 'MiniCPM5 15B'; poids = 9; hf = 'https://huggingface.co/openbmb/MiniCPM5-15B-A2.5B-GGUF/resolve/b88a7997e986940c7c55bb6f584ff73d2322ae66'
    fichiers = @(, @('MiniCPM5-15B-A2.5B-Q4_K_M.gguf', 9115883936, '658e7b698a9ad0a7bd061b9a676a48c5c6acc0cf8bb98e327d6b3c8b306cf523'))
    opt = '--ctx-size 32768 --temp 0.7 --top-p 0.8 --top-k 20 --min-p 0 --presence-penalty 1.5' }
  qwen4 = @{ nom = 'Qwen 4 35B'; poids = 32; hf = 'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/3260a77d6f04ad2a5b227b1915b6a1d148140fad/UD-IQ4_XS'
    fichiers = @(@('Qwen4-35B-A3B-UD-IQ4_XS-00001-of-00002.gguf', 20516282464, '9ac1d6d207656af457571f7acd06896f0af1a71c40cd14ea1c99d2c1d2bd1832'), @('Qwen4-35B-A3B-UD-IQ4_XS-00002-of-00002.gguf', 11520258240, '419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4'))
    opt = '--ctx-size 32768 --temp 1.0 --top-p 0.95 --top-k 20 --min-p 0' }
}
if (-not $MODELES.ContainsKey($M)) { Arret "modèle inconnu : $M (lfm3, minicpm5 ou qwen4)." }
$X = $MODELES[$M]; $OPT = $X.opt
if ($SYS -eq 'nvidia') {
  $OPT += ' -ngl 99'
  if ($M -eq 'qwen4' -and $LIBRE -lt 10500) { $OPT += ' --n-cpu-moe 32 --no-op-offload -ot per_layer_token_embd=CPU -ctk q8_0 -ctv q8_0 --load-mode mmap --lazy-mode on' }
  elseif ($M -eq 'qwen4' -and $LIBRE -lt 23500) { $CACHE = $LIBRE - 3300 - 700; $OPT += ' --cpu-moe --load-mode mmap --lazy-mode on'; if ($CACHE -ge 500) { $OPT += " --moe-cache-mib $CACHE" } }
  $ARCHIVES = @(@("llama-$BUILD-bin-win-cuda-12.4-x64.zip", '0a95aeee1a1289fb88b982f40885d9a404a5d924d127c8f8b75e6242a24a9591'), @('cudart-llama-bin-win-cuda-12.4-x64.zip', '8c79a9b226de4b3cacfd1f83d24f962d0773be79f1e7b75c6af4ded7e32ae1d6'))
} else { $ARCHIVES = @(, @("llama-$BUILD-bin-win-cpu-x64.zip", '1c61e1b217253870cd32b1f8b066c8d9873776b30a3f26720f33468361dd78f8')) }
Dire "Ta machine : $MACHINE"; Dire "Ton modèle : $($X.nom) ($($X.poids) Go à télécharger)"
if (-not $env:IA_MODELE -and $TOTAL -ge 11000 -and $LIBRE -lt 10500) { Write-Host '    Ta carte est déjà bien remplie. Ferme ce qui l''utilise et relance : Qwen 4 tournera avec les réglages plus rapides.' }
if ($Voir) { return }

# 3. Les téléchargements (un fichier coupé reprend où il en était)
New-Item -ItemType Directory -Force -Path "$DIR\modele", "$DIR\archives" | Out-Null
$LLAMA = "$DIR\llama-$BUILD-$SYS"
if (-not (Test-Path "$LLAMA\complet")) {
  foreach ($a in $ARCHIVES) {
    $z = "$DIR\archives\$($a[0])"; Dire "Téléchargement du moteur : $($a[0])"
    & curl.exe -fL --retry 5 --progress-bar -o $z "$GH/$($a[0])"; if ($LASTEXITCODE -ne 0) { Arret 'téléchargement coupé, relance le script.' }
    if ((Empreinte $z) -ne $a[1]) { Arret "$($a[0]) n'a pas la bonne empreinte, relance le script." }
    Expand-Archive -Force -Path $z -DestinationPath $LLAMA; Remove-Item $z
  }
  New-Item -ItemType File -Force "$LLAMA\complet" | Out-Null
}
$BIN = (Get-ChildItem $LLAMA -Recurse -Filter llama-server.exe | Select-Object -First 1).FullName
if (-not $BIN) { Arret 'le moteur est introuvable dans l''archive.' }
foreach ($f in $X.fichiers) {
  $c = "$DIR\modele\$($f[0])"; if (Test-Path "$c.ok") { Dire "$($f[0]) est déjà là"; continue }
  if (-not (Test-Path $c)) {
    $fait = if (Test-Path "$c.part") { (Get-Item "$c.part").Length } else { 0 }
    $place = (New-Object IO.DriveInfo ([IO.Path]::GetPathRoot((Resolve-Path $DIR).Path))).AvailableFreeSpace
    if ($place -lt ($f[1] - $fait + 2GB)) { Arret "pas assez de place pour $($f[0])." }
    Dire "Téléchargement de $($f[0])"
    if ($fait -lt $f[1]) {
      for ($i = 0; $i -lt 10; $i++) { & curl.exe -fL --progress-bar -C - -o "$c.part" "$($X.hf)/$($f[0])"; if ($LASTEXITCODE -eq 0) { break }; Start-Sleep 5 }
      if ($LASTEXITCODE -ne 0) { Arret 'téléchargement coupé. Relance le script, il reprend où il en était.' }
    }
    Move-Item -Force "$c.part" $c
  }
  Dire "Vérification de $($f[0])"
  if ((Empreinte $c) -ne $f[2]) { Remove-Item $c; Arret "$($f[0]) n'a pas la bonne empreinte. Il est effacé, relance le script." }
  New-Item -ItemType File -Force "$c.ok" | Out-Null
}

# 4. La commande mon-ia. Les réglages passent par une variable pour éviter les guillemets imbriqués de Windows.
@"
`$D = `$PSScriptRoot; `$U = 'http://127.0.0.1:$PORT'; `$NOM = '$($X.nom)'; `$BIN = '$($BIN.Replace("'", "''"))'
`$ARGS_IA = '--host 127.0.0.1 --port $PORT --alias $M --jinja --parallel 1 --reasoning off $OPT'
`$MODELE = '$("$DIR\modele\$($X.fichiers[0][0])".Replace("'", "''"))'; `$env:CUDA_DEVICE_ORDER = 'PCI_BUS_ID'; `$env:CUDA_VISIBLE_DEVICES = '$GPU'
"@ | Set-Content -Encoding UTF8 "$DIR\mon-ia.ps1"
@'
# Usage : mon-ia demarrer | arreter | etat | vitesse
$quoi = if ($args.Count) { $args[0] } else { 'etat' }; $ProgressPreference = 'SilentlyContinue'
function Marche { try { (Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 "$U/health").StatusCode -eq 200 } catch { $false } }
switch ($quoi) {
  'demarrer' { if (Marche) { "Une IA répond déjà sur $U"; break }
    $p = Start-Process -FilePath $BIN -ArgumentList "$ARGS_IA -m `"$MODELE`"" -WindowStyle Hidden -PassThru -RedirectStandardError "$D\journal.log" -RedirectStandardOutput "$D\sortie.log"
    $p.Id | Set-Content "$D\ia.pid"; Write-Host "Chargement de $NOM" -NoNewline
    foreach ($i in 1..300) { if ((Marche) -or $p.HasExited) { break }; Write-Host '.' -NoNewline; Start-Sleep 1 }; Write-Host ''
    if (Marche) { "$NOM est prêt : $U"; Start-Process $U } else { 'Ça ne démarre pas. Fin du journal :'; Get-Content "$D\journal.log" -Tail 5 } }
  'arreter' { if (Test-Path "$D\ia.pid") { $q = Get-Process -Id (Get-Content "$D\ia.pid") -ErrorAction SilentlyContinue; if ($q -and $q.Path -eq $BIN) { $q | Stop-Process -Force }; Remove-Item "$D\ia.pid" }; "$NOM est arrêté." }
  'etat' { if (Marche) { "$NOM tourne : $U" } else { "$NOM est arrêté." } }
  'vitesse' { if (-not (Marche)) { 'Lance d''abord : mon-ia demarrer'; break }
    $r = Invoke-RestMethod -TimeoutSec 300 -Method Post -ContentType 'application/json' -Body '{"messages":[{"role":"user","content":"Raconte en dix phrases comment on fabrique le pain."}],"max_tokens":400}' "$U/v1/chat/completions"
    '{0:n1} tokens par seconde' -f $r.timings.predicted_per_second }
  default { 'Usage : mon-ia demarrer | arreter | etat | vitesse' }
}
'@ | Add-Content -Encoding UTF8 "$DIR\mon-ia.ps1"
"@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0mon-ia.ps1`" %*" | Set-Content -Encoding ASCII "$DIR\mon-ia.cmd"
Dire "C'est installé dans $DIR. Pour la suite : $DIR\mon-ia.cmd demarrer, arreter, etat ou vitesse."
& "$DIR\mon-ia.cmd" demarrer
