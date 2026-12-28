# Qwen 4 avec Strata et le MTP, réglé selon ta mémoire · OPENSOURCE LAB (28/12/2026) · Windows 10 et 11, carte NVIDIA
#
# Ce que fait ce script : il regarde ta carte et ta RAM, choisit la version de Qwen4-35B-A3B qui va avec, installe Strata
# (version 0.2.44, empreinte vérifiée), télécharge le modèle, active le MTP et le démarre sur ton PC.
# Pas de droits administrateur, rien d'ouvert sur le réseau.
#
# Usage : double clic sur les fichiers .bat, ou  .\strata-qwen4.ps1 [-Quoi installer|lancer|ouvrir|vitesse|arreter] [-Simuler] [-Dossier D:\IA]
param(
  [ValidateSet('installer', 'lancer', 'ouvrir', 'vitesse', 'arreter')][string]$Quoi = 'installer',
  [string]$Dossier = '',        # où ranger le modèle (par défaut, le dossier de Strata)
  [switch]$Simuler              # montre le choix et la commande, n'installe rien
)
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
$VERSION = 'v0.2.44'; $EMPREINTE = '231b6323ecd99b42ac645056a9c5d162b2e1610ad6d4a8956b24de996c86dde9'
$SITE = "https://github.com/Niko1221/Strata/releases/download/$VERSION"
$NOM = 'opensource-lab-qwen4'; $U = 'http://127.0.0.1:8080'
$BASE = if ($env:STRATA_DATA_DIR) { $env:STRATA_DATA_DIR } else { Join-Path $env:LOCALAPPDATA 'Strata' }
$STRATA = Join-Path $BASE 'terminal\current\bin\strata.cmd'
function Dire($m) { Write-Host '==> ' -ForegroundColor Cyan -NoNewline; Write-Host $m }
function Arret($m) { Write-Host ''; Write-Host "Arrêt : $m" -ForegroundColor Red; exit 1 }
trap { Write-Host ''; Write-Host "Erreur inattendue : $_" -ForegroundColor Red; exit 1 }
function Strata($liste) {
  $ErrorActionPreference = 'Continue'      # un message d'information de Strata ne doit pas arrêter le script
  & $STRATA @liste | Out-Host
  return $LASTEXITCODE
}
function Marche { try { [void](Invoke-RestMethod -TimeoutSec 4 "$U/v1/models"); $true } catch { $false } }
function Lancer {
  if (Marche) { Dire "Le serveur tourne déjà : $U"; return }
  if (-not (Test-Path $STRATA)) { Arret 'Strata n''est pas installé. Double clic sur 1-INSTALLER-QWEN4.bat.' }
  Dire 'Démarrage de Qwen 4'
  if ((Strata @('launch', '--preset', $NOM, '--yes', '--no-tui')) -ne 0) { Arret 'Strata n''a pas démarré. La raison est écrite juste au-dessus.' }
}
function Vitesse {
  if (-not (Marche)) { Arret 'Qwen 4 ne tourne pas. Double clic sur 2-LANCER-QWEN4.bat.' }
  Dire 'Mesure : une page web de 600 tokens (la première réponse est plus lente, elle ne compte pas)'
  $m = (Invoke-RestMethod "$U/v1/models").data[0].id
  foreach ($n in 40, 600) {
    $c = @{ model = $m; max_tokens = $n; temperature = 0; reasoning_effort = 'none'; messages = @(@{ role = 'user'; content = 'Write a complete HTML page for a bakery, with its CSS.' }) } | ConvertTo-Json -Depth 5
    $t = [Diagnostics.Stopwatch]::StartNew()
    $r = Invoke-RestMethod -TimeoutSec 1800 -Method Post -ContentType 'application/json' -Body $c "$U/v1/chat/completions"
  }
  Write-Host ('    {0:n0} tokens par seconde (lecture de la demande comprise)' -f ($r.usage.completion_tokens / $t.Elapsed.TotalSeconds)) -ForegroundColor Green
}
if ($Quoi -eq 'lancer') { Lancer; Dire "Prêt : $U"; exit 0 }
if ($Quoi -eq 'ouvrir') { Lancer; Start-Process $U; exit 0 }
if ($Quoi -eq 'vitesse') { Vitesse; exit 0 }
if ($Quoi -eq 'arreter') { if (Test-Path $STRATA) { exit (Strata @('launch', '--stop')) }; Arret 'Strata n''est pas installé.' }

# 1. La machine ----------------------------------------------------------------------------------------------------
$smi = Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue
if (-not $smi) { Arret 'pas de carte NVIDIA trouvée, ou pilote absent. Installe le pilote depuis nvidia.com/drivers, redémarre, puis relance.' }
$cartes = @(& $smi.Source '--query-gpu=name,memory.total,memory.used' '--format=csv,noheader,nounits' | ForEach-Object { $a = $_ -split ',\s*'; [pscustomobject]@{ nom = $a[0]; go = [math]::Round([int]$a[1] / 1024, 1); pris = [int]$a[2] } })
$carte = $cartes | Sort-Object go -Descending | Select-Object -First 1
if (-not $carte) { Arret 'la carte NVIDIA ne répond pas. Redémarre le PC, puis relance.' }
$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
Dire "Ta machine : $($carte.nom), $($carte.go) Go de mémoire vidéo, $ram Go de RAM"
if ($carte.go -lt 5.5) { Arret 'il faut au moins 6 Go de mémoire vidéo pour garder le MTP actif.' }
if ($ram -lt 15) { Arret 'il faut au moins 16 Go de RAM.' }

# 2. Le choix ------------------------------------------------------------------------------------------------------
# Compact, Balanced et Ultra suivent la règle de Strata (qwen4_fit.py). « UD-IQ4_XS » est le réglage de la vidéo.
$plus = @()
if ($carte.go -ge 30) { $modele = 'Ultra'; $disque = 41; $pourquoi = 'ta carte peut porter la plus grosse version' }
elseif ($carte.go -ge 22) { $modele = 'Balanced'; $disque = 38; $pourquoi = 'version moyenne, pour une carte de 24 Go' }
elseif ($carte.go -ge 11.5 -and $ram -ge 60) { $modele = 'UD-IQ4_XS'; $disque = 35; $plus = @('--set', 'mtp-q4=all'); $pourquoi = 'le réglage de la vidéo : 4 bits, comme sur ma RTX 3060 avec 64 Go de RAM' }
else { $modele = 'Compact'; $disque = 28; $pourquoi = 'la version légère, une partie du modèle ira dans ta RAM' }
Dire "Version choisie : $modele ($pourquoi)"
if ($carte.go -lt 11.5) {
  Write-Host '    Carte de moins de 12 Go : sur ma RTX 2060 SUPER 8 Go, llama.cpp allait deux à trois fois plus vite que Strata.' -ForegroundColor Yellow
  Write-Host '    Le bon dossier pour toi : https://github.com/svoer/opensource-lab/tree/main/episodes/14-qwen4-petite-config' -ForegroundColor Yellow
}
if ($carte.pris -gt 1500) { Write-Host "    $($carte.pris) Mo de ta carte sont déjà pris : ferme les jeux et les logiciels qui l'utilisent." -ForegroundColor Yellow }
$liste = @('launch', '--family', 'qwen4-35b-a3b', '--model', $modele, '--mtp', 'on', '--draft-vocab', 'latin') + $plus + @('--port', '8080', '--save-preset', $NOM, '--yes', '--no-tui')
if ($Dossier) { $liste += @('--data-dir', $Dossier) }
$ou = if ($Dossier) { $Dossier } else { $BASE }
$libre = [math]::Round((New-Object IO.DriveInfo ([IO.Path]::GetPathRoot([IO.Path]::GetFullPath($ou)))).AvailableFreeSpace / 1e9)
Dire "Disque : $libre Go libres, il en faut environ $($disque + 8) la première fois"
Dire "Commande : strata $($liste -join ' ')"
if ($Simuler) { Write-Host 'Simulation : rien n''a été installé.'; exit 0 }
if ($libre -lt $disque + 8 -and -not (Test-Path $STRATA)) { Arret 'pas assez de place. Libère de la place, ou choisis un autre disque : .\strata-qwen4.ps1 -Dossier D:\IA' }

# 3. Strata --------------------------------------------------------------------------------------------------------
if (-not (Test-Path $STRATA)) {
  Dire "Installation de Strata $VERSION (environ 65 Mo)"
  [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
  $f = Join-Path ([IO.Path]::GetTempPath()) "strata-install-$VERSION.ps1"
  Invoke-WebRequest -UseBasicParsing -TimeoutSec 120 "$SITE/install.ps1" -OutFile $f
  if ((Get-FileHash -LiteralPath $f -Algorithm SHA256).Hash.ToLower() -ne $EMPREINTE) { Arret 'l''installeur de Strata n''a pas la bonne empreinte. Rien n''a été installé.' }
  $env:STRATA_FEED = $SITE
  & powershell.exe -NoProfile -ExecutionPolicy Bypass -File $f | Out-Host
  $env:STRATA_FEED = $null
  if (-not (Test-Path $STRATA)) { Arret 'l''installation de Strata a échoué. La raison est écrite juste au-dessus.' }
}

# 4. Le modèle et le démarrage ---------------------------------------------------------------------------------------
Dire "Téléchargement du modèle puis démarrage. C'est long la première fois ; si ça coupe, relance ce fichier, il reprend."
if ((Strata $liste) -ne 0) { Arret 'Strata n''est pas allé au bout. La raison est écrite juste au-dessus. Relance ce fichier : ce qui est téléchargé est gardé.' }
Vitesse
Dire "C'est prêt : $U"
