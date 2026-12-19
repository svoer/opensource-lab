# Qwen 4 sur un petit PC - OPENSOURCE LAB. Les outils autour du modèle, un par double clic.
# Appelé par les fichiers .bat du dossier. Usage : outils.ps1 -Quoi lancer|discussion|arreter|pi|opencode|coder-pi|coder-opencode
param([string]$Quoi = '', [string]$Dossier = (Join-Path $env:USERPROFILE 'qwen4'))
$ErrorActionPreference = 'Stop'; $ProgressPreference = 'SilentlyContinue'
function Dire($m) { Write-Host '==> ' -ForegroundColor Cyan -NoNewline; Write-Host $m }
function Detail($m) { Write-Host "    $m" }
function Attention($m) { Write-Host "Attention : $m" -ForegroundColor Yellow }
function Arret($m) { Write-Host ''; Write-Host "Arrêt : $m" -ForegroundColor Red; exit 1 }

$CMD = Join-Path $Dossier 'qwen4.cmd'
$COMMANDE = Join-Path $Dossier 'qwen4-commande.ps1'
if (-not (Test-Path -LiteralPath $CMD) -or -not (Test-Path -LiteralPath $COMMANDE)) {
  Arret "Qwen 4 n'est pas encore installé. Fais d'abord un double clic sur 1-INSTALLER-QWEN4-CARTE-8-GO.bat (ou AUTRE-CARTE-QUE-8-GO.bat si ta carte na pas 8 Go)."
}
# Les réglages posés par l'installeur : adresse, nom du modèle, taille du contexte.
$tete = [string](Get-Content -LiteralPath $COMMANDE -Raw -Encoding UTF8)
function Lu($nom, $defaut) { if ($tete -match "(?m)^\`$$nom = '?([^'\r\n]+)'?") { return $Matches[1] } return $defaut }
$U = Lu 'U' 'http://127.0.0.1:8080'
$ALIAS = Lu 'ALIAS' 'qwen4-35b-a3b'
$FOURNISSEUR = Lu 'FOURNISSEUR' 'qwen4-local'
$CTX = [int](Lu 'CTX' '49152')
$QUANT = Lu 'QUANT' 'UD-IQ2_XS'
$sansBom = New-Object Text.UTF8Encoding $false
$PROJETS = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'projets-qwen4'

function Demarrer {
  Dire 'Lancement de Qwen 4. La toute première fois, compte jusqu''à 10 minutes : le modèle est lu sur le disque.'
  # Lancé à part : la sortie va droit à l'écran, et on n'attend pas le serveur qui reste en route derrière.
  $p = Start-Process -FilePath $env:ComSpec -ArgumentList "/c `"`"$CMD`" demarrer`"" -NoNewWindow -PassThru
  $p.WaitForExit()
  try { $r = Invoke-WebRequest -UseBasicParsing -TimeoutSec 5 "$U/health"; return ($r.StatusCode -eq 200) } catch { return $false }
}

function AvoirNode {
  $env:Path = "$env:Path;$env:ProgramFiles\nodejs;$env:APPDATA\npm"
  if ((Get-Command node.exe -ErrorAction SilentlyContinue) -and (Get-Command npm.cmd -ErrorAction SilentlyContinue)) { return }
  Dire 'Node.js manque (Pi et OpenCode en ont besoin). Je l''installe avec winget, l''outil d''installation de Windows.'
  if (-not (Get-Command winget.exe -ErrorAction SilentlyContinue)) {
    Arret 'winget est introuvable sur ce PC. Installe Node.js 22 LTS depuis https://nodejs.org (bouton vert, puis Suivant jusqu''au bout) et relance ce fichier.'
  }
  Detail 'Windows peut afficher une fenêtre « Voulez-vous autoriser… » : réponds Oui.'
  & winget.exe install --id OpenJS.NodeJS.LTS -e --accept-package-agreements --accept-source-agreements
  $env:Path = "$env:Path;$env:ProgramFiles\nodejs;$env:APPDATA\npm"
  if (-not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) {
    Arret 'Node.js ne s''est pas installé. Installe-le depuis https://nodejs.org puis relance ce fichier.'
  }
  Dire "Node.js est installé : $(& node.exe --version)"
}

# Lit un fichier JSON existant, le sauvegarde, et rend l'objet (ou $null s'il est illisible).
function LireJson($fichier) {
  if (-not (Test-Path -LiteralPath $fichier)) { return New-Object psobject }
  $texte = [string](Get-Content -LiteralPath $fichier -Raw -Encoding UTF8)
  if (-not $texte.Trim()) { return New-Object psobject }
  $copie = "$fichier.sauvegarde-$(Get-Date -Format 'yyyyMMdd-HHmmss')"
  Copy-Item -LiteralPath $fichier -Destination $copie
  Detail "Ton fichier existant est sauvegardé : $copie"
  try { $j = $texte | ConvertFrom-Json } catch { return $null }
  if ($j -isnot [pscustomobject]) { return $null }
  return $j
}
function Poser($objet, $nom, $valeur) { $objet | Add-Member -NotePropertyName $nom -NotePropertyValue $valeur -Force }
function Sous($objet, $nom) {
  if (-not $objet.PSObject.Properties[$nom] -or $null -eq $objet.$nom) { Poser $objet $nom (New-Object psobject) }
  return $objet.$nom
}

function InstallerPi {
  AvoirNode
  Dire 'Installation de Pi : npm install -g @earendil-works/pi-coding-agent'
  & npm.cmd install -g '@earendil-works/pi-coding-agent'
  if ($LASTEXITCODE -ne 0) { Arret 'npm n''a pas réussi à installer Pi. Vérifie ta connexion et relance ce fichier.' }
  $dossierPi = Join-Path $env:USERPROFILE '.pi\agent'
  New-Item -ItemType Directory -Force -Path $dossierPi | Out-Null
  $fichier = Join-Path $dossierPi 'models.json'
  $j = LireJson $fichier
  if ($null -eq $j) { Arret "ton fichier $fichier n'a pas pu être lu, je n'y touche pas. Renomme-le puis relance ce fichier." }
  $bloc = [ordered]@{
    baseUrl = "$U/v1"; api = 'openai-completions'; apiKey = 'local'
    compat  = [ordered]@{ supportsDeveloperRole = $false; supportsReasoningEffort = $false }
    models  = @([ordered]@{
        id = $ALIAS; name = "Qwen4-35B-A3B $QUANT (chez toi)"
        reasoning = $true; input = @('text'); contextWindow = $CTX; maxTokens = [Math]::Min(16384, [int]($CTX / 2))
        cost = [ordered]@{ input = 0; output = 0; cacheRead = 0; cacheWrite = 0 }
      })
  }
  Poser (Sous $j 'providers') $FOURNISSEUR $bloc
  [IO.File]::WriteAllText($fichier, ($j | ConvertTo-Json -Depth 20), $sansBom)
  Dire 'Pi est installé et branché sur Qwen 4.'
  Detail 'Pour coder avec : double clic sur 6-CODER-AVEC-PI.bat'
}

function InstallerOpenCode {
  AvoirNode
  Dire 'Installation d''OpenCode : npm install -g opencode-ai'
  & npm.cmd install -g 'opencode-ai'
  if ($LASTEXITCODE -ne 0) { Arret 'npm n''a pas réussi à installer OpenCode. Vérifie ta connexion et relance ce fichier.' }
  $dossierOc = Join-Path $env:USERPROFILE '.config\opencode'
  New-Item -ItemType Directory -Force -Path $dossierOc | Out-Null
  $fichier = Join-Path $dossierOc 'opencode.json'
  $j = LireJson $fichier
  if ($null -eq $j) { Arret "ton fichier $fichier n'a pas pu être lu, je n'y touche pas. Renomme-le puis relance ce fichier." }
  Poser $j '$schema' 'https://opencode.ai/config.json'
  $modeles = New-Object psobject
  Poser $modeles $ALIAS ([ordered]@{ name = "Qwen4 35B A3B $QUANT"; limit = [ordered]@{ context = $CTX; output = [Math]::Min(16384, [int]($CTX / 2)) } })
  $bloc = [ordered]@{ npm = '@ai-sdk/openai-compatible'; name = 'Qwen 4 chez toi'; options = [ordered]@{ baseURL = "$U/v1" }; models = $modeles }
  Poser (Sous $j 'provider') $FOURNISSEUR $bloc
  Poser $j 'model' "$FOURNISSEUR/$ALIAS"
  [IO.File]::WriteAllText($fichier, ($j | ConvertTo-Json -Depth 20), $sansBom)
  Dire 'OpenCode est installé et branché sur Qwen 4.'
  Detail 'Pour coder avec : double clic sur 7-CODER-AVEC-OPENCODE.bat'
}

function Coder($outil) {
  $env:Path = "$env:Path;$env:ProgramFiles\nodejs;$env:APPDATA\npm"
  $exe = if ($outil -eq 'pi') { 'pi.cmd' } else { 'opencode.cmd' }
  $bat = if ($outil -eq 'pi') { '4-INSTALLER-PI.bat' } else { '5-INSTALLER-OPENCODE.bat' }
  if (-not (Get-Command $exe -ErrorAction SilentlyContinue)) { Arret "$outil n'est pas installé. Fais d'abord un double clic sur $bat." }
  if (-not (Demarrer)) { Arret 'Qwen 4 n''a pas démarré. Regarde le message au-dessus, puis relance.' }
  New-Item -ItemType Directory -Force -Path $PROJETS | Out-Null
  Set-Location -LiteralPath $PROJETS
  Dire "Tu es dans $PROJETS : tout ce que l'IA écrit arrive dans ce dossier."
  Detail 'Écris ta demande en français, puis Entrée. Exemple : crée un jeu de serpent dans un fichier index.html'
  Detail 'Pour quitter : Ctrl+C deux fois.'
  if ($outil -eq 'pi') { & pi.cmd --model "$FOURNISSEUR/$ALIAS" } else { & opencode.cmd --model "$FOURNISSEUR/$ALIAS" }
}

switch ($Quoi) {
  'lancer' {
    if (Demarrer) { Dire "Qwen 4 tourne. Pour lui parler : double clic sur 3-OUVRIR-LA-DISCUSSION.bat (ou ouvre $U dans ton navigateur)." }
    else { Arret 'Qwen 4 n''a pas démarré. Regarde le message au-dessus.' }
  }
  'discussion' {
    if (-not (Demarrer)) { Arret 'Qwen 4 n''a pas démarré. Regarde le message au-dessus.' }
    Dire "J'ouvre la page de discussion dans ton navigateur : $U"
    Detail 'Rien ne sort de ton PC : cette page est servie par ta propre machine.'
    Start-Process $U
  }
  'arreter' { & $CMD arreter | Out-Host }
  'pi' { InstallerPi }
  'opencode' { InstallerOpenCode }
  'coder-pi' { Coder 'pi' }
  'coder-opencode' { Coder 'opencode' }
  default { Arret 'il manque -Quoi. Valeurs : lancer, discussion, arreter, pi, opencode, coder-pi, coder-opencode.' }
}
