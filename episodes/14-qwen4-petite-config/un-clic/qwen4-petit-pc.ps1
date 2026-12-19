# Qwen 4 sur un petit PC, en un clic, pour Windows 10 et 11 · OPENSOURCE LAB (19/12/2026)
#
# Le script regarde ta carte NVIDIA, ta RAM et ton disque, choisit le fichier de Qwen4-35B-A3B et les réglages
# qui vont avec, télécharge le moteur llama.cpp officiel et le modèle (empreintes SHA-256 vérifiées), installe la
# commande « qwen4 », puis propose de brancher l'agent de code Pi.
# Tout va dans %USERPROFILE%\qwen4. Pas de droits administrateur, rien d'ouvert sur le réseau.
#
# Usage : double clic sur 1-INSTALLER-QWEN4-CARTE-8-GO.bat (ou AUTRE-CARTE-QUE-8-GO.bat), ou dans PowerShell :
#   .\qwen4-petit-pc.ps1 [-Profil <nom>] [-Dossier <chemin>] [-Oui] [-SansPi]
param(
  [string]$Profil = '',
  [string]$Dossier = (Join-Path $env:USERPROFILE 'qwen4'),
  [switch]$Oui,
  [switch]$SansPi
)

# ---------------------------------------------------------------------------------------------------------------
# LA TABLE DES PROFILS : c'est ici qu'on corrige à la main.
# Elle est lue de haut en bas, du plus exigeant au plus modeste. Le premier profil dont la machine remplit
# vramMinGo ET ramMinGo ET la place disque est retenu.
#   nom        : ce qu'on tape après -Profil pour forcer ce choix
#   vramMinGo  : mémoire de la carte graphique demandée, en Go
#   ramMinGo   : mémoire vive demandée, en Go
#   quant      : 'UD-IQ2_XS' (24,5 Go sur le disque) ou 'UD-Q4_K_M' (35,2 Go)
#   ctx        : taille du contexte, mise à la place de {CTX}
#   args       : arguments de llama-server. {MODELE} = chemin du fichier, {THREADS} = cœurs physiques, {CTX} = ctx
#   mesure     : texte libre affiché tel quel s'il n'est pas vide (vitesse mesurée, machine du banc)
# ---------------------------------------------------------------------------------------------------------------
$PROFILS = @(
  # Reglages a cache d experts (les experts restent en RAM, la carte garde les plus utilises) + brouillon MTP.
  # mesure vide = profil pas encore mesure sur cette taille de carte.
  @{ nom = 'iq2-12go'; vramMinGo = 12; ramMinGo = 16; quant = 'UD-IQ2_XS'; ctx = 49152; mesure = ''
     args = '-m {MODELE} --cpu-moe --moe-cache-mib 7000 --moe-cache-cpu-share 0.9 -lm none -c {CTX} -ub 256 -np 1 -fit off -ctk q8_0 -ctv q8_0 -t {THREADS} --jinja --spec-type draft-mtp --spec-draft-n-max 2' },
  @{ nom = 'iq2-8go'; vramMinGo = 8; ramMinGo = 16; quant = 'UD-IQ2_XS'; ctx = 49152; mesure = 'Mesure du 19/12/2026 sur RTX 2060 SUPER 8 Go + 16 Go de RAM : 40 a 44 tokens/s en discussion, 43 a 47 sur du code (1re reponse plus lente).'
     args = '-m {MODELE} --cpu-moe --moe-cache-mib 3500 --moe-cache-cpu-share 0.9 -lm none -c {CTX} -ub 256 -np 1 -fit off -ctk q8_0 -ctv q8_0 -t {THREADS} --jinja --spec-type draft-mtp --spec-draft-n-max 2' },
  @{ nom = 'iq2-6go'; vramMinGo = 6; ramMinGo = 16; quant = 'UD-IQ2_XS'; ctx = 32768; mesure = ''
     args = '-m {MODELE} --cpu-moe --moe-cache-mib 2000 --moe-cache-cpu-share 0.9 -lm none -c {CTX} -ub 256 -np 1 -fit off -ctk q8_0 -ctv q8_0 -t {THREADS} --jinja --spec-type draft-mtp --spec-draft-n-max 2' },
  @{ nom = 'iq2-4go'; vramMinGo = 4; ramMinGo = 16; quant = 'UD-IQ2_XS'; ctx = 16384; mesure = 'Reglage essaye sur une carte de 8 Go en n occupant que 3,5 Go : 28 tokens/s en discussion, 38 sur du code. Pas essaye sur une vraie carte de 4 Go.'
     args = '-m {MODELE} --cpu-moe --moe-cache-mib 600 --moe-cache-cpu-share 0.9 -lm none -c {CTX} -ub 256 -np 1 -fit off -ctk q8_0 -ctv q8_0 -t {THREADS} --jinja --spec-type draft-mtp --spec-draft-n-max 2' }
)
# Ajouté à tous les profils : les réglages de tirage conseillés pour Qwen 4 (les mêmes que dans mon-ia.ps1).
$REGLAGES_COMMUNS = '--temp 1.0 --top-p 0.95 --top-k 20 --min-p 0'

# Les fichiers du modèle (dépôt Hugging Face unsloth/Qwen4-35B-A3B-GGUF). Tailles en octets, empreintes SHA-256.
$HF = 'https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/resolve/main'
$QUANTS = @{
  'UD-IQ2_XS' = @{ taille = 12954108000; sha = '790e2aa968be66f52fd0a0c0d34d41f7f4c1695e63bdb6e72212027076a2b155' }
  'UD-Q4_K_M' = @{ taille = 23664328800; sha = 'd37d19099ff3c2eebc58c0bea9e0919fb4a1a4697d61e6081660762489b5f433' }
}
# Le 2e fichier est le même pour tous les quants : on ne le télécharge qu'une fois.
$PARTIE2 = @{ taille = 11520258240; sha = '419b93856e79a6f2338160d98d3b6b75042c57786af92c3010405b7b808dc4b4' }

# Le moteur : llama.cpp officiel, version b12973, CUDA 12.4 pour Windows.
$BUILD = 'b12973'
$GH = "https://github.com/ggml-org/llama.cpp/releases/download/$BUILD"
$ARCHIVES = @(
  @{ nom = "llama-$BUILD-bin-win-cuda-12.4-x64.zip"; taille = 375547479; sha = 'a66111df88e53aef4cfb17309be34b5f368b8a072168efbf8764b49a7dff7aa2' },
  @{ nom = 'cudart-llama-bin-win-cuda-12.4-x64.zip'; taille = 391443627; sha = '8c79a9b226de4b3cacfd1f83d24f962d0773be79f1e7b75c6af4ded7e32ae1d6' }
)

$PORT = 8080
$ALIAS = 'qwen4-35b-a3b'          # nom du modèle vu par l'API et par Pi
$FOURNISSEUR = 'qwen4-local'      # nom du fournisseur écrit dans le models.json de Pi
$PAQUET_PI = '@earendil-works/pi-coding-agent'
$MARGE = 5000000000               # 5 Go gardés libres en plus de ce qu'on télécharge

# ---------------------------------------------------------------------------------------------------------------
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
function Dire($m) { Write-Host '==> ' -ForegroundColor Cyan -NoNewline; Write-Host $m }
function Detail($m) { Write-Host "    $m" }
function Attention($m) { Write-Host "Attention : $m" -ForegroundColor Yellow }
function Arret($m) { Write-Host ''; Write-Host "Arrêt : $m" -ForegroundColor Red; exit 1 }
function Go($octets) { '{0:n1} Go' -f ($octets / 1000000000) }
function Empreinte($f) { (Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLower() }
function Guillemets($s) { "'" + ([string]$s).Replace("'", "''") + "'" }
function Demander($question) {
  if ($Oui) { return $true }
  while ($true) {
    $r = (Read-Host "$question (O/N)").Trim().ToLower()
    if ($r -eq 'o' -or $r -eq 'oui') { return $true }
    if ($r -eq 'n' -or $r -eq 'non') { return $false }
  }
}
trap { Write-Host ''; Write-Host "Erreur inattendue : $_" -ForegroundColor Red; exit 1 }

if ($env:PROCESSOR_ARCHITECTURE -ne 'AMD64') { Arret 'ce script est fait pour un processeur Intel ou AMD 64 bits.' }
if (-not (Get-Command curl.exe -ErrorAction SilentlyContinue)) { Arret 'il manque curl.exe (présent dans Windows 10 et 11 à jour).' }
if ($Profil -and -not ($PROFILS | Where-Object { $_.nom -eq $Profil })) {
  Arret "profil inconnu : $Profil. Profils possibles : $(($PROFILS | ForEach-Object { $_.nom }) -join ', ')."
}
$Dossier = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($Dossier)
$DOSSIER_MODELE = Join-Path $Dossier 'modele'

# 1. La machine -------------------------------------------------------------------------------------------------
$smi = $null
$c = Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue
if ($c) { $smi = $c.Source }
if (-not $smi) {
  foreach ($chemin in @("$env:SystemRoot\System32\nvidia-smi.exe", "$env:ProgramFiles\NVIDIA Corporation\NVSMI\nvidia-smi.exe")) {
    if (Test-Path $chemin) { $smi = $chemin; break }
  }
}
$cartes = @()
if ($smi) {
  try {
    $env:CUDA_DEVICE_ORDER = 'PCI_BUS_ID'
    $lignes = @(& $smi '--query-gpu=index,memory.total,memory.free,name' '--format=csv,noheader,nounits')
    if ($LASTEXITCODE -eq 0) {
      foreach ($l in $lignes) {
        $a = $l -split ',\s*'
        if ($a.Count -ge 4) { $cartes += [pscustomobject]@{ i = $a[0].Trim(); total = [int]$a[1]; libre = [int]$a[2]; nom = $a[3].Trim() } }
      }
    }
  } catch { $cartes = @() }
}
if (-not $cartes.Count) {
  $nvidia = $null
  try { $nvidia = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -match 'NVIDIA' } | Select-Object -First 1 } catch { }
  if ($nvidia) {
    Arret "ta carte $($nvidia.Name) est là, mais son pilote ne répond pas (nvidia-smi introuvable ou en erreur). Installe le pilote NVIDIA depuis nvidia.com/drivers, redémarre, puis relance."
  }
  Arret 'pas de carte graphique NVIDIA trouvée. Ce script a besoin d''une carte NVIDIA avec au moins 4 Go de mémoire.'
}
$CARTE = $cartes | Sort-Object total -Descending | Select-Object -First 1
$VRAM = [math]::Round($CARTE.total / 1024, 1)

$ramOctets = 0
try { $ramOctets = (Get-CimInstance Win32_PhysicalMemory | Measure-Object Capacity -Sum).Sum } catch { }
if (-not $ramOctets) { $ramOctets = (Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory }
$RAM = [int][math]::Round($ramOctets / 1GB)

$COEURS = [int](Get-CimInstance Win32_Processor | Measure-Object NumberOfCores -Sum).Sum
if ($COEURS -lt 1) { $COEURS = [Math]::Max(1, [int]([Environment]::ProcessorCount / 2)) }

$racine = [IO.Path]::GetPathRoot($Dossier)
function PlaceLibre {
  try { return (New-Object IO.DriveInfo $racine).AvailableFreeSpace }
  catch { Arret "impossible de lire la place libre de $racine. Choisis un dossier sur un disque de ce PC avec -Dossier." }
}
$LIBRE = PlaceLibre

$typeDisque = ''
try {
  $part = Get-Partition -DriveLetter ($racine.Substring(0, 1)) -ErrorAction Stop
  $dp = Get-PhysicalDisk -ErrorAction Stop | Where-Object { "$($_.DeviceId)" -eq "$($part.DiskNumber)" } | Select-Object -First 1
  if ($dp) { $typeDisque = "$($dp.MediaType)" }
} catch { }

Write-Host ''
Dire 'Ta machine'
Detail "Carte graphique : $($CARTE.nom)"
Detail "Mémoire vidéo   : $VRAM Go ($($CARTE.libre) Mio libres en ce moment)"
Detail "Mémoire vive    : $RAM Go"
Detail "Processeur      : $COEURS cœurs physiques"
Detail "Disque $racine     : $(Go $LIBRE) libres"

if ($VRAM -lt 4) { Arret "ta carte a $VRAM Go de mémoire vidéo. Il en faut au moins 4 pour ce modèle." }
if ($RAM -lt 16) { Arret "ton PC a $RAM Go de mémoire vive. Il en faut au moins 16 pour ce modèle." }

# 2. Le profil --------------------------------------------------------------------------------------------------
function Fichiers($quant) {
  $n1 = "Qwen4-35B-A3B-$quant-00001-of-00002.gguf"; $n2 = "Qwen4-35B-A3B-$quant-00002-of-00002.gguf"
  @(
    @{ nom = $n1; url = "$HF/$quant/$n1"; chemin = (Join-Path $DOSSIER_MODELE $n1); taille = $QUANTS[$quant].taille; sha = $QUANTS[$quant].sha },
    @{ nom = $n2; url = "$HF/$quant/$n2"; chemin = (Join-Path $DOSSIER_MODELE $n2); taille = $PARTIE2.taille; sha = $PARTIE2.sha }
  )
}
# Un 2e fichier déjà vérifié, téléchargé pour un autre quant (même contenu, autre nom).
function Jumeau($f) {
  if (-not (Test-Path $DOSSIER_MODELE)) { return $null }
  Get-ChildItem -LiteralPath $DOSSIER_MODELE -Filter '*-00002-of-00002.gguf' |
    Where-Object { $_.Name -ne $f.nom -and $_.Length -eq $f.taille -and (Test-Path "$($_.FullName).ok") } |
    Select-Object -First 1
}
function ResteFichier($f) {
  if (Test-Path -LiteralPath $f.chemin) { return 0 }
  if ($f.sha -eq $PARTIE2.sha -and (Jumeau $f)) { return 0 }
  $fait = 0
  if (Test-Path -LiteralPath "$($f.chemin).part") { $fait = (Get-Item -LiteralPath "$($f.chemin).part").Length }
  return [Math]::Max(0, $f.taille - $fait)
}
$LLAMA = Join-Path $Dossier "llama-$BUILD-cuda12.4"
$resteMoteur = 0
if (-not (Test-Path (Join-Path $LLAMA 'complet'))) { $resteMoteur = ($ARCHIVES | ForEach-Object { $_.taille } | Measure-Object -Sum).Sum }
function ResteProfil($p) {
  $t = $resteMoteur
  foreach ($f in (Fichiers $p.quant)) { $t += (ResteFichier $f) }
  return $t
}

$P = $null; $ecartes = @()
if ($Profil) {
  $P = $PROFILS | Where-Object { $_.nom -eq $Profil } | Select-Object -First 1
  $pourquoi = 'tu l''as demandé avec -Profil.'
  if ($VRAM -lt $P.vramMinGo -or $RAM -lt $P.ramMinGo) {
    Attention "ce profil demande $($P.vramMinGo) Go de mémoire vidéo et $($P.ramMinGo) Go de RAM. Ta machine a moins : ça peut ne pas démarrer."
  }
  if ($LIBRE -lt ((ResteProfil $P) + $MARGE)) {
    Arret "pas assez de place sur $racine. Il faut $(Go ((ResteProfil $P) + $MARGE)) libres ($(Go (ResteProfil $P)) à télécharger + 5 Go de marge), il y en a $(Go $LIBRE)."
  }
} else {
  foreach ($x in $PROFILS) {
    if ($VRAM -lt $x.vramMinGo) { $ecartes += "$($x.nom) : il demande $($x.vramMinGo) Go de mémoire vidéo"; continue }
    if ($RAM -lt $x.ramMinGo) { $ecartes += "$($x.nom) : il demande $($x.ramMinGo) Go de RAM"; continue }
    if ($LIBRE -lt ((ResteProfil $x) + $MARGE)) { $ecartes += "$($x.nom) : il demande $(Go ((ResteProfil $x) + $MARGE)) libres sur le disque"; continue }
    $P = $x; break
  }
  if (-not $P) {
    Detail 'Aucun profil ne passe :'
    foreach ($e in $ecartes) { Detail "  $e" }
    $parPlace = @($ecartes | Where-Object { $_ -match 'disque' })
    if ($parPlace.Count) { Arret "pas assez de place sur $racine ($(Go $LIBRE) libres). Libère de la place ou choisis un autre disque avec -Dossier, puis relance." }
    Arret 'aucun profil de la table ne correspond à cette machine.'
  }
  $pourquoi = "c'est le premier de la table qui passe (il demande $($P.vramMinGo) Go de mémoire vidéo, $($P.ramMinGo) Go de RAM et $(Go ((ResteProfil $P) + $MARGE)) libres)."
}
$FICHIERS = Fichiers $P.quant
$A_TELECHARGER = ResteProfil $P
$tailleModele = ($FICHIERS | ForEach-Object { $_.taille } | Measure-Object -Sum).Sum

Write-Host ''
Dire "Profil choisi : $($P.nom)"
Detail "Pourquoi : $pourquoi"
foreach ($e in $ecartes) { Detail "Écarté : $e" }
Detail "Modèle : Qwen4-35B-A3B $($P.quant), $(Go $tailleModele) sur le disque, contexte $($P.ctx)"
if ($P.mesure) { Detail $P.mesure }
Detail "À télécharger : $(Go $A_TELECHARGER) (modèle depuis huggingface.co, moteur llama.cpp $BUILD depuis github.com)"
Detail "Dossier : $Dossier"
if ($typeDisque -eq 'HDD') {
  Attention "$racine est un disque dur mécanique. Le modèle est lu sur le disque pendant la génération : ce sera lent. Un SSD est conseillé (-Dossier pour en choisir un autre)."
}
if (($CARTE.total - $CARTE.libre) -gt 1500) {
  Attention "$($CARTE.total - $CARTE.libre) Mio de ta carte sont déjà pris. Ferme les jeux et les logiciels qui l'utilisent avant de démarrer le modèle."
}
Write-Host ''
if (-not (Demander 'On installe ?')) { Write-Host 'Rien n''a été installé.'; exit 0 }

# 3. Les téléchargements (un fichier coupé reprend où il en était) --------------------------------------------------
New-Item -ItemType Directory -Force -Path $Dossier, $DOSSIER_MODELE, (Join-Path $Dossier 'archives') | Out-Null

function Telecharger($url, $dest, $taille, $sha, $titre) {
  if ((Test-Path -LiteralPath "$dest.ok") -and (Test-Path -LiteralPath $dest) -and ((Get-Item -LiteralPath $dest).Length -eq $taille)) {
    Dire "$titre : déjà là et vérifié."; return
  }
  if (-not (Test-Path -LiteralPath $dest)) {
    $part = "$dest.part"; $fait = 0
    if (Test-Path -LiteralPath $part) { $fait = (Get-Item -LiteralPath $part).Length }
    if ($fait -gt $taille) { Remove-Item -LiteralPath $part; $fait = 0 }
    # Si le fichier est déjà entier, on n'appelle pas curl : « -C - » sur un fichier complet renvoie une erreur 416.
    if ($fait -lt $taille) {
      if ((PlaceLibre) -lt ($taille - $fait + 1000000000)) { Arret "plus assez de place sur $racine pour $titre." }
      if ($fait -gt 0) { Dire "Téléchargement de $titre : reprise à $(Go $fait) sur $(Go $taille)" }
      else { Dire "Téléchargement de $titre ($(Go $taille))" }
      $code = 1
      for ($i = 0; $i -lt 10; $i++) {
        & curl.exe -fL --progress-bar -C - -o $part $url
        $code = $LASTEXITCODE
        if ($code -eq 0) { break }
        if ((Test-Path -LiteralPath $part) -and ((Get-Item -LiteralPath $part).Length -ge $taille)) { $code = 0; break }
        Detail 'Coupure, nouvel essai dans 5 secondes.'
        Start-Sleep -Seconds 5
      }
      if ($code -ne 0) { Arret "le téléchargement de $titre a été coupé. Vérifie ta connexion et relance : il reprend où il en était." }
    }
    Move-Item -Force -LiteralPath $part -Destination $dest
  }
  Dire "Vérification de $titre"
  if ($taille -gt 2000000000) { Detail "Fichier de $(Go $taille) : compte une à deux minutes sur un SSD, bien plus sur un disque dur." }
  $bon = ((Get-Item -LiteralPath $dest).Length -eq $taille)
  if ($bon) { $bon = ((Empreinte $dest) -eq $sha) }
  if (-not $bon) {
    Move-Item -Force -LiteralPath $dest -Destination "$dest.incomplet"
    Arret "$titre n'a pas la bonne empreinte : le fichier est abîmé ou a changé. Il est gardé sous $dest.incomplet (tu peux le supprimer). Relance le script pour le télécharger à nouveau."
  }
  Set-Content -LiteralPath "$dest.ok" -Value $sha -Encoding ASCII
}

if ($resteMoteur -gt 0) {
  foreach ($a in $ARCHIVES) {
    $z = Join-Path $Dossier "archives\$($a.nom)"
    Telecharger "$GH/$($a.nom)" $z $a.taille $a.sha "moteur $($a.nom)"
    Dire "Décompression de $($a.nom)"
    Expand-Archive -Force -LiteralPath $z -DestinationPath $LLAMA
    Remove-Item -LiteralPath $z, "$z.ok" -ErrorAction SilentlyContinue
  }
  New-Item -ItemType File -Force -Path (Join-Path $LLAMA 'complet') | Out-Null
}
$BIN = (Get-ChildItem -LiteralPath $LLAMA -Recurse -Filter llama-server.exe | Select-Object -First 1).FullName
if (-not $BIN) { Arret "llama-server.exe est introuvable dans $LLAMA. Supprime ce dossier et relance." }

foreach ($f in $FICHIERS) {
  if ($f.sha -eq $PARTIE2.sha -and -not (Test-Path -LiteralPath $f.chemin)) {
    $j = Jumeau $f
    if ($j) {
      Dire "$($f.nom) : même fichier que $($j.Name), pas de nouveau téléchargement."
      $lie = $false
      try { New-Item -ItemType HardLink -Path $f.chemin -Value $j.FullName -ErrorAction Stop | Out-Null; $lie = $true } catch { $lie = $false }
      if ($lie) { Set-Content -LiteralPath "$($f.chemin).ok" -Value $f.sha -Encoding ASCII }
      else {
        if ((PlaceLibre) -lt ($f.taille + 1000000000)) { Arret "plus assez de place sur $racine pour copier $($f.nom)." }
        Detail 'Lien impossible sur ce disque, copie du fichier.'
        Copy-Item -LiteralPath $j.FullName -Destination $f.chemin
      }
    }
  }
  Telecharger $f.url $f.chemin $f.taille $f.sha $f.nom
}

# 4. La commande qwen4 ----------------------------------------------------------------------------------------------
$modele1 = $FICHIERS[0].chemin
$argsProfil = $P.args.Replace('{THREADS}', "$COEURS").Replace('{CTX}', "$($P.ctx)")
if ($argsProfil.Contains('{MODELE}')) { $argsProfil = $argsProfil.Replace('{MODELE}', "`"$modele1`"") }
else { $argsProfil = "-m `"$modele1`" $argsProfil" }
$LIGNE = "--host 127.0.0.1 --port $PORT --alias $ALIAS $REGLAGES_COMMUNS $argsProfil"

$tete = @(
  "# Écrit par qwen4-petit-pc.ps1 le $(Get-Date -Format 'dd/MM/yyyy HH:mm'). Relance l'installeur pour changer de profil.",
  "`$D = `$PSScriptRoot",
  "`$U = 'http://127.0.0.1:$PORT'",
  "`$BIN = $(Guillemets $BIN)",
  "`$LIGNE = $(Guillemets $LIGNE)",
  "`$PROFIL = $(Guillemets $P.nom)",
  "`$QUANT = $(Guillemets $P.quant)",
  "`$CTX = $($P.ctx)",
  "`$MESURE = $(Guillemets $P.mesure)",
  "`$ALIAS = $(Guillemets $ALIAS)",
  "`$FOURNISSEUR = $(Guillemets $FOURNISSEUR)",
  "`$GPU = $(Guillemets $CARTE.i)",
  ''
) -join "`r`n"

$corps = @'
# Usage : qwen4 demarrer | arreter | etat | vitesse | reglages | pi | desinstaller
$ProgressPreference = 'SilentlyContinue'
$quoi = 'aide'; $reste = @()
if ($args.Count -ge 1) { $quoi = "$($args[0])".ToLower() }
if ($args.Count -ge 2) { $reste = @($args[1..($args.Count - 1)]) }
$env:CUDA_DEVICE_ORDER = 'PCI_BUS_ID'; $env:CUDA_VISIBLE_DEVICES = $GPU

function Marche { try { (Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 "$U/health").StatusCode -eq 200 } catch { $false } }
function Demarrer {
  if (Marche) { Write-Host "Qwen 4 tourne déjà : $U"; return $true }
  $p = Start-Process -FilePath $BIN -ArgumentList $LIGNE -WindowStyle Hidden -PassThru -RedirectStandardError "$D\journal.log" -RedirectStandardOutput "$D\sortie.log"
  $p.Id | Set-Content "$D\qwen4.pid"
  Write-Host 'Chargement de Qwen 4 (plusieurs minutes la première fois)' -NoNewline
  $chrono = [Diagnostics.Stopwatch]::StartNew()
  while ($chrono.Elapsed.TotalSeconds -lt 900 -and -not $p.HasExited) {
    if (Marche) { break }
    Write-Host '.' -NoNewline; Start-Sleep -Seconds 3
  }
  Write-Host ''
  if (Marche) {
    Write-Host "Qwen 4 est prêt en $([int]$chrono.Elapsed.TotalSeconds) s."
    Write-Host "Pour discuter, ouvre cette adresse dans ton navigateur : $U"
    return $true
  }
  Write-Host 'Ça ne démarre pas. Fin du journal :' -ForegroundColor Red
  if (Test-Path "$D\journal.log") { Get-Content "$D\journal.log" -Tail 8 }
  Write-Host "Journal complet : $D\journal.log"
  if (-not $p.HasExited) { $p | Stop-Process -Force }
  Remove-Item "$D\qwen4.pid" -ErrorAction SilentlyContinue
  return $false
}
function Arreter {
  if (Test-Path "$D\qwen4.pid") {
    $q = Get-Process -Id ([int](Get-Content "$D\qwen4.pid")) -ErrorAction SilentlyContinue
    if ($q -and $q.Path -eq $BIN) { $q | Stop-Process -Force }
    Remove-Item "$D\qwen4.pid" -ErrorAction SilentlyContinue
  }
}

switch ($quoi) {
  'demarrer' { [void](Demarrer) }
  'arreter' { Arreter; Write-Host 'Qwen 4 est arrêté.' }
  'etat' { if (Marche) { Write-Host "Qwen 4 tourne : $U" } else { Write-Host 'Qwen 4 est arrêté. Pour le lancer : qwen4 demarrer' } }
  'vitesse' {
    if (-not (Marche)) { Write-Host 'Lance d''abord : qwen4 demarrer'; break }
    Write-Host 'Mesure en cours (300 tokens)...'
    $corpsJson = '{"messages":[{"role":"user","content":"Raconte en dix phrases comment on fabrique le pain."}],"max_tokens":300}'
    try {
      $r = Invoke-RestMethod -TimeoutSec 1800 -Method Post -ContentType 'application/json' -Body $corpsJson "$U/v1/chat/completions"
      Write-Host ('{0:n1} tokens par seconde ({1} tokens produits)' -f $r.timings.predicted_per_second, $r.timings.predicted_n)
    } catch { Write-Host "La mesure a échoué : $_" -ForegroundColor Red }
  }
  'reglages' {
    Write-Host "Profil  : $PROFIL"
    Write-Host "Modèle  : Qwen4-35B-A3B $QUANT, contexte $CTX"
    if ($MESURE) { Write-Host "Mesure  : $MESURE" }
    Write-Host 'Commande :'
    Write-Host "`"$BIN`" $LIGNE"
  }
  'pi' {
    if (-not (Get-Command pi.cmd -ErrorAction SilentlyContinue)) {
      Write-Host 'Pi n''est pas installé. Double clic sur 4-INSTALLER-PI.bat.'; break
    }
    if (-not (Demarrer)) { break }
    & pi.cmd --model "$FOURNISSEUR/$ALIAS" @reste
  }
  'desinstaller' {
    Arreter
    $chemins = @([string](Get-Item 'HKCU:\Environment').GetValue('Path', '', 'DoNotExpandEnvironmentNames') -split ';' | Where-Object { $_ })
    $gardes = @($chemins | Where-Object { $_.TrimEnd('\') -ine $D.TrimEnd('\') })
    if ($gardes.Count -ne $chemins.Count) {
      Set-ItemProperty -Path 'HKCU:\Environment' -Name Path -Value ($gardes -join ';') -Type ExpandString
      [Environment]::SetEnvironmentVariable('QWEN4_MAJ', '1', 'User'); [Environment]::SetEnvironmentVariable('QWEN4_MAJ', $null, 'User')
    }
    Write-Host 'Qwen 4 est arrêté et la commande qwen4 est retirée du PATH.'
    Write-Host "Il reste à supprimer le dossier : $D"
    Write-Host "Pi, si tu l'as installé : npm uninstall -g @earendil-works/pi-coding-agent, puis retire le bloc `"$FOURNISSEUR`" de $env:USERPROFILE\.pi\agent\models.json"
  }
  default {
    Write-Host 'Usage : qwen4 demarrer | arreter | etat | vitesse | reglages | pi | desinstaller'
    Write-Host '  demarrer      lance le modèle et donne l''adresse de la discussion'
    Write-Host '  arreter       arrête le modèle et libère la carte graphique'
    Write-Host '  etat          dit si le modèle tourne'
    Write-Host '  vitesse       mesure les tokens par seconde sur 300 tokens'
    Write-Host '  reglages      montre le profil et la ligne de commande'
    Write-Host '  pi            lance l''agent de code Pi dans le dossier courant, sur ce modèle'
    Write-Host '  desinstaller  arrête tout et retire la commande du PATH'
  }
}
'@

$avecBom = New-Object Text.UTF8Encoding $true
$sansBom = New-Object Text.UTF8Encoding $false
$CMD = Join-Path $Dossier 'qwen4.cmd'
# Le script porte un autre nom que la commande : sinon PowerShell lancerait qwen4.ps1 à la place de qwen4.cmd.
[IO.File]::WriteAllText((Join-Path $Dossier 'qwen4-commande.ps1'), $tete + ($corps -replace "`r?`n", "`r`n"), $avecBom)
[IO.File]::WriteAllText($CMD, "@echo off`r`npowershell -NoProfile -ExecutionPolicy Bypass -File `"%~dp0qwen4-commande.ps1`" %*`r`n", [Text.Encoding]::ASCII)

# Le dossier dans le PATH de l'utilisateur (pas celui du système : aucun droit administrateur).
$chemins = @([string](Get-Item 'HKCU:\Environment').GetValue('Path', '', 'DoNotExpandEnvironmentNames') -split ';' | Where-Object { $_ })
if (-not ($chemins | Where-Object { $_.TrimEnd('\') -ieq $Dossier.TrimEnd('\') })) {
  Set-ItemProperty -Path 'HKCU:\Environment' -Name Path -Value ((@($chemins) + $Dossier) -join ';') -Type ExpandString
  # Écrire puis retirer une variable prévient Windows que l'environnement a changé.
  [Environment]::SetEnvironmentVariable('QWEN4_MAJ', '1', 'User'); [Environment]::SetEnvironmentVariable('QWEN4_MAJ', $null, 'User')
  $env:Path = "$env:Path;$Dossier"
}
Write-Host ''
Dire "La commande qwen4 est installée dans $Dossier."

# 5. Pi, l'agent de code (au choix) ---------------------------------------------------------------------------------
function BrancherPi {
  if (-not (Get-Command node.exe -ErrorAction SilentlyContinue) -or -not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) {
    Attention 'Node.js n''est pas installé, Pi en a besoin. Installe Node 22 LTS depuis https://nodejs.org puis double clic sur 4-INSTALLER-PI.bat. Le modèle, lui, est prêt.'
    return
  }
  Dire "Installation de Pi avec Node $(& node.exe --version) : npm install -g $PAQUET_PI"
  & npm.cmd install -g $PAQUET_PI
  if ($LASTEXITCODE -ne 0) { Attention 'npm n''a pas réussi à installer Pi. Le modèle, lui, est prêt.'; return }

  $bloc = [ordered]@{
    baseUrl = "http://127.0.0.1:$PORT/v1"
    api     = 'openai-completions'
    apiKey  = 'local'
    compat  = [ordered]@{ supportsDeveloperRole = $false; supportsReasoningEffort = $false }
    models  = @(
      [ordered]@{
        id = $ALIAS; name = "Qwen4-35B-A3B $($P.quant) (llama.cpp en local, port $PORT)"
        reasoning = $true; input = @('text'); contextWindow = [int]$P.ctx; maxTokens = [Math]::Min(16384, [int]($P.ctx / 2))
        cost = [ordered]@{ input = 0; output = 0; cacheRead = 0; cacheWrite = 0 }
      }
    )
  }
  $dossierPi = Join-Path $env:USERPROFILE '.pi\agent'
  New-Item -ItemType Directory -Force -Path $dossierPi | Out-Null
  $fichier = Join-Path $dossierPi 'models.json'
  $texte = ''
  if (Test-Path -LiteralPath $fichier) { $texte = [string](Get-Content -LiteralPath $fichier -Raw -Encoding UTF8) }
  if ($texte.Trim()) {
    $copie = "$fichier.sauvegarde-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
    Copy-Item -LiteralPath $fichier -Destination $copie
    Detail "Ton models.json existant est sauvegardé : $copie"
    $j = $null
    try { $j = $texte | ConvertFrom-Json } catch { $j = $null }
    if ($null -eq $j -or $j -isnot [pscustomobject]) {
      $aCote = Join-Path $Dossier 'pi-a-fusionner.json'
      [IO.File]::WriteAllText($aCote, (([ordered]@{ providers = [ordered]@{ $FOURNISSEUR = $bloc } }) | ConvertTo-Json -Depth 20), $sansBom)
      Attention "ton models.json n'a pas pu être lu, il n'a pas été modifié. Le bloc à y ajouter à la main est dans $aCote"
      return
    }
    if (-not $j.PSObject.Properties['providers'] -or $null -eq $j.providers) {
      $j | Add-Member -NotePropertyName providers -NotePropertyValue (New-Object psobject) -Force
    }
    $j.providers | Add-Member -NotePropertyName $FOURNISSEUR -NotePropertyValue $bloc -Force
  } else {
    $j = [ordered]@{ providers = [ordered]@{ $FOURNISSEUR = $bloc } }
  }
  [IO.File]::WriteAllText($fichier, ($j | ConvertTo-Json -Depth 20), $sansBom)
  Dire "Pi est branché sur Qwen 4 ($fichier, fournisseur `"$FOURNISSEUR`")."
  Detail 'Pour coder avec : ouvre un terminal dans le dossier de ton projet et tape  qwen4 pi'
}
if (-not $SansPi) {
  Write-Host ''
  if (Demander 'Brancher aussi Pi, l''agent de code qui travaille avec ce modèle ?') { BrancherPi }
}

# 6. La suite -------------------------------------------------------------------------------------------------------
Write-Host ''
Dire 'C''est installé.'
Detail 'Sans rien taper : double clic sur 3-OUVRIR-LA-DISCUSSION.bat pour lui parler, 4-INSTALLER-PI.bat pour coder avec.'
Detail 'Ouvre une NOUVELLE fenêtre de terminal, puis :'
Detail '  qwen4 demarrer   lance le modèle et donne l''adresse de la discussion'
Detail '  qwen4 vitesse    mesure la vitesse sur ta machine'
Detail '  qwen4 arreter    libère la carte graphique'
Write-Host ''
if (Demander 'Démarrer Qwen 4 maintenant ?') {
  & $CMD arreter | Out-Null
  & $CMD demarrer
}
