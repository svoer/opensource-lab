# OPENSOURCE LAB - Installation guidée de Nexus H3
# ComfyUI portable, les extensions de Nexus, les modèles et le flux du tuto,
# puis le branchement de ton IA de texte (Ollama, LM Studio, ton serveur ou rien).
#
# Lancement normal : double-clic sur « Installer Nexus H3.bat ».
# Lancement sans questions (pour tester) :
#   installer.ps1 -Dossier F:\NexusH3 -AccepteLicence -IA ollama -Modele qwen3:30b -SansLancer
param(
    [string]$Dossier = "",
    [switch]$AccepteLicence,
    [ValidateSet("", "ollama", "lmstudio", "serveur", "aucune")]
    [string]$IA = "",
    [string]$Adresse = "",
    [string]$Modele = "",
    [switch]$SansLancer,
    [switch]$SansVerifier,
    [switch]$SansModeles
)

$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
$Kit = Split-Path -Parent $PSScriptRoot
# tout ce qui s'affiche est aussi écrit dans ce fichier : c'est lui qu'on envoie en cas de souci
try { Start-Transcript -Path (Join-Path $Kit "journal-installation.txt") -Append | Out-Null } catch { }
trap { Write-Host ""; Write-Host ("  ERREUR ligne {0} : {1}" -f $_.InvocationInfo.ScriptLineNumber, $_) -ForegroundColor Red; Write-Host "  Envoie le fichier journal-installation.txt (à côté de l'installeur) si tu demandes de l'aide."; try { Stop-Transcript | Out-Null } catch { }; exit 1 }
$Questions = -not ($Dossier -and $AccepteLicence -and $IA)

# --- Ce qui est installé, à des versions figées (testées pour le tuto) --------
$ComfyVersion = "v0.50.0"
$ComfyUrl = "https://github.com/Comfy-Org/ComfyUI/releases/download/$ComfyVersion/ComfyUI_windows_portable_nvidia.7z"
$SeptZipUrl = "https://www.7-zip.org/a/7zr.exe"
$Extensions = @(
    @{ Nom = "ComfyUI-H3-Motion-Context";    Depot = "NikoDemon80/ComfyUI-H3-Motion-Context";    Ref = "e05df9ed29de1e2f45d0cc5e2eed5add57f90584"; Role = "Nexus, le grand nœud (version 1.3.0)" },
    @{ Nom = "geiru_context_suite";          Depot = "roycho87/geiru_context_suite";             Ref = "15d9ac37928507cf6eeafd6fc5bee854e9b8d1cd"; Role = "la protection des raccords entre les plans" },
    @{ Nom = "Comfyui-MMH3-UltimateUpscale"; Depot = "bbaudio-2025/Comfyui-MMH3-UltimateUpscale"; Ref = "c10e114aedd74cde458adcca43ed53dd47f7bd69"; Role = "l'agrandissement des prises" }
)
$HF = "https://huggingface.co"
$Modeles = @(
    @{ Dossier = "diffusion_models";      Nom = "10Eros_Max_8stepTurbo_v1.0_ref2va_orthfix_int8.safetensors"; Url = "$HF/TenStrip/10Eros-Max/resolve/main/10Eros_Max_8stepTurbo_v1.0_ref2va_orthfix_int8.safetensors"; Taille = 20197375632; Sha = "267331410282a5dab628632d62db1fbac4e96f4e3f8d488099cf33a58bb8e1d2"; Role = "le modèle vidéo" },
    @{ Dossier = "text_encoders";         Nom = "qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors"; Url = "$HF/Comfy-Org/MiniMax-H3/resolve/main/text_encoders/qwen3vl_32b_minimax_h3_nvfp4_awq.safetensors"; Taille = 15687142551; Sha = "35a88d51044231fe332301d7a62aa81e3f2cba62febeb446e2c1e3e0ef76f2c6"; Role = "l'encodeur qui lit ta description" },
    @{ Dossier = "vae";                   Nom = "minimax_h3_video_vae_int8_convrot.safetensors"; Url = "$HF/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_video_vae_int8_convrot.safetensors"; Taille = 2811065184; Sha = "52a2c8c73583c86e4f41cdcce3a6ad0ea562987bc0bf3d60a0cef5f5c8e60c0e"; Role = "le décodeur de l'image" },
    @{ Dossier = "vae";                   Nom = "minimax_h3_audio_vae_fp32.safetensors"; Url = "$HF/Comfy-Org/MiniMax-H3/resolve/main/vae/minimax_h3_audio_vae_fp32.safetensors"; Taille = 605254808; Sha = "8e505d95dd1561d47abd43d4238fd40d9bb1ae9e147ed0a4cba778d76ae4db48"; Role = "le décodeur du son" },
    @{ Dossier = "latent_upscale_models"; Nom = "minimax_h3_latent_upscaler_3d_v1_bf16.safetensors"; Url = "$HF/Comfy-Org/MiniMax-H3/resolve/main/latent_upscale_models/minimax_h3_latent_upscaler_3d_v1_bf16.safetensors"; Taille = 690592992; Sha = "4f57821f5837f32f7142b67d815606dbd7550f194e5c769f7d6c3f83b146a5e6"; Role = "l'agrandisseur" },
    @{ Dossier = "frame_interpolation";   Nom = "rife_v4.26_heavy.safetensors"; Url = "$HF/Comfy-Org/Frame-Interpolation/resolve/main/frame_interpolation/rife_v4.26_heavy.safetensors"; Taille = 22908216; Sha = "d2448f68503134b8c7c5430ce6032d6c76681a9a72f0ea8e0a56c7bee813482f"; Role = "les images intermédiaires (48 i/s, facultatif)" }
)

# --- Affichage ----------------------------------------------------------------
function Titre($n, $texte) { Write-Host ""; Write-Host ("=" * 64) -ForegroundColor DarkCyan; Write-Host (" Étape {0} sur 8 · {1}" -f $n, $texte) -ForegroundColor Cyan; Write-Host ("=" * 64) -ForegroundColor DarkCyan }
function Info($t) { Write-Host "  $t" }
function Bien($t) { Write-Host "  OK  $t" -ForegroundColor Green }
function Alerte($t) { Write-Host "  !!  $t" -ForegroundColor Yellow }
function Stop-Installation($t) { Write-Host ""; Write-Host "  ARRÊT : $t" -ForegroundColor Red; Write-Host "  Rien n'est cassé : relance l'installeur quand c'est réglé, il reprend où il s'était arrêté." ; exit 1 }
function Demander($question, $defaut) {
    if (-not $Questions) { return $defaut }
    $r = Read-Host ("  {0} [{1}]" -f $question, $defaut)
    if ([string]::IsNullOrWhiteSpace($r)) { return $defaut } else { return $r.Trim() }
}
function Choisir($question, $options) {
    if (-not $Questions) { return 1 }
    for ($i = 0; $i -lt $options.Count; $i++) { Write-Host ("    {0}. {1}" -f ($i + 1), $options[$i]) }
    while ($true) {
        $r = Read-Host "  $question (tape le numéro)"
        $n = 0
        if ([int]::TryParse($r, [ref]$n) -and $n -ge 1 -and $n -le $options.Count) { return $n }
        Alerte "Tape un numéro entre 1 et $($options.Count)."
    }
}
function Telecharger($url, $cible) {
    # curl.exe est livré avec Windows 10 et 11 ; -C - reprend un fichier commencé
    $a = @("-L", "--fail", "--retry", "5", "--retry-delay", "5", "-C", "-", "-o", $cible, $url)
    & curl.exe @a
    if ($LASTEXITCODE -ne 0) { Stop-Installation "le téléchargement de $(Split-Path -Leaf $cible) a échoué (code $LASTEXITCODE). Vérifie ta connexion." }
}
function Lire-Json($url, $secondes = 4) {
    try { return Invoke-RestMethod -Uri $url -TimeoutSec $secondes -UseBasicParsing } catch { return $null }
}

Clear-Host
Write-Host ""
Write-Host "  OPENSOURCE LAB · Installation de Nexus H3" -ForegroundColor Cyan
Write-Host "  ComfyUI, Nexus, les modèles et le flux du tuto, en une fois."
Write-Host "  Compte environ 45 Go de téléchargement. Tu peux fermer la fenêtre à tout moment :"
Write-Host "  en la relançant, l'installation reprend où elle s'était arrêtée."

# --- 1. La machine ------------------------------------------------------------
Titre 1 "Vérifier ton PC"
$smi = Get-Command nvidia-smi.exe -ErrorAction SilentlyContinue
if (-not $smi) { Stop-Installation "je ne trouve pas de carte graphique NVIDIA (nvidia-smi absent). Installe le pilote NVIDIA à jour depuis nvidia.com, puis relance." }
$gpu = (& nvidia-smi.exe --query-gpu=name,memory.total,driver_version --format=csv,noheader,nounits | Select-Object -First 1).Split(",") | ForEach-Object { $_.Trim() }
$vram = [math]::Round([double]$gpu[1] / 1024)
$ram = [math]::Round((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
Bien ("Carte graphique : {0}, {1} Go de mémoire vidéo (pilote {2})" -f $gpu[0], $vram, $gpu[2])
Bien ("Mémoire vive : {0} Go" -f $ram)
if ($vram -lt 12) { Alerte "Moins de 12 Go de mémoire vidéo : ça peut marcher, mais ce sera lent et il faudra baisser la taille des plans." }
if ($ram -lt 32) { Alerte "Moins de 32 Go de mémoire vive : les modèles débordent dans la mémoire vive, prévois 32 Go ou plus." }

# --- 2. Le dossier ------------------------------------------------------------
Titre 2 "Choisir où installer"
# seulement les disques internes du PC (pas les lecteurs réseau ni les clés USB)
$locaux = @(Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object { $_.DeviceID.Substring(0, 1) })
$disques = Get-PSDrive -PSProvider FileSystem | Where-Object { $_.Free -gt 0 -and $locaux -contains $_.Name } | Sort-Object Free -Descending
$propose = if ($Dossier) { $Dossier } else { Join-Path ($disques[0].Root) "NexusH3" }
Info "Choisis un disque avec au moins 60 Go libres. Évite un dossier synchronisé (OneDrive)."
foreach ($d in $disques) { Info ("  {0} {1} Go libres" -f $d.Root, [math]::Round($d.Free / 1GB)) }
$Dossier = Demander "Dossier d'installation" $propose
while ($Dossier -notmatch '^[A-Za-z]:\\[^:*?"<>|]*$' -or $Dossier -match '^[A-Za-z]:\\$') {
    Info "Donne un chemin complet, par exemple $propose"
    $Dossier = Demander "Dossier d'installation" $propose
}
New-Item -ItemType Directory -Force -Path $Dossier | Out-Null
$libre = [math]::Round((Get-PSDrive -Name ($Dossier.Substring(0, 1))).Free / 1GB)
if ($libre -lt $(if ($SansModeles) { 10 } else { 60 }) -and -not (Test-Path (Join-Path $Dossier "ComfyUI_windows_portable\ComfyUI\models\diffusion_models\$($Modeles[0].Nom)"))) {
    Stop-Installation "il reste $libre Go sur ce disque, il en faut 60. Libère de la place ou choisis un autre disque."
}
Bien "Installation dans $Dossier ($libre Go libres)"

# --- 3. La licence ------------------------------------------------------------
Titre 3 "La licence du modèle MiniMax H3"
Info "Le modèle vidéo est diffusé sous la « MiniMax H3 Community License »."
Info "Elle ne couvre pas l'Union européenne, le Royaume-Uni, la Corée du Sud et les États-Unis :"
Info "dans ces pays, il faut demander une autorisation à MiniMax (gratuite pour un particulier) :"
Info "  https://platform.minimax.io/h3-license"
Info "Le texte complet : https://huggingface.co/MiniMaxAI/MiniMax-H3/blob/main/LICENSE"
Info "Le modèle 10Eros est une version retouchée par la communauté, sous la même licence."
if (-not $AccepteLicence) {
    $r = Read-Host "  As-tu lu la licence, et ton pays est-il couvert ou as-tu l'autorisation ? Tape OUI pour continuer"
    if ($r.Trim().ToUpper() -ne "OUI") { Stop-Installation "licence non acceptée." }
}
Bien "Licence acceptée"

# --- 4. ComfyUI ---------------------------------------------------------------
Titre 4 "Installer ComfyUI $ComfyVersion (version portable officielle)"
$Portable = Join-Path $Dossier "ComfyUI_windows_portable"
$Comfy = Join-Path $Portable "ComfyUI"
$Python = Join-Path $Portable "python_embeded\python.exe"
if (Test-Path $Python) {
    Bien "ComfyUI est déjà là, je passe."
} else {
    $tmp = Join-Path $Dossier "telechargements"
    New-Item -ItemType Directory -Force -Path $tmp | Out-Null
    $sept = Join-Path $tmp "7zr.exe"
    $archive = Join-Path $tmp "ComfyUI_windows_portable_nvidia.7z"
    Info "Téléchargement de l'outil de décompression 7-Zip..."
    Telecharger $SeptZipUrl $sept
    Info "Téléchargement de ComfyUI (2 Go)..."
    Telecharger $ComfyUrl $archive
    Info "Décompression (une à deux minutes)..."
    & $sept x -y "-o$Dossier" $archive | Out-Null
    if ($LASTEXITCODE -ne 0 -or -not (Test-Path $Python)) { Remove-Item $archive -Force -ErrorAction SilentlyContinue; Stop-Installation "la décompression de ComfyUI a échoué. L'archive est effacée, relance pour la retélécharger." }
    Remove-Item $archive -Force
    Bien "ComfyUI installé dans $Portable"
}

# --- 5. Les extensions ----------------------------------------------------------
Titre 5 "Installer Nexus et ses deux extensions"
$Nodes = Join-Path $Comfy "custom_nodes"
foreach ($e in $Extensions) {
    $cible = Join-Path $Nodes $e.Nom
    if (Test-Path (Join-Path $cible "__init__.py")) { Bien "$($e.Nom) déjà installé ($($e.Role))"; continue }
    $zip = Join-Path $env:TEMP "$($e.Nom).zip"
    $ext = Join-Path $env:TEMP "$($e.Nom)-ext"
    Telecharger "https://codeload.github.com/$($e.Depot)/zip/$($e.Ref)" $zip
    Remove-Item $ext -Recurse -Force -ErrorAction SilentlyContinue
    Expand-Archive -Path $zip -DestinationPath $ext -Force
    $racine = Get-ChildItem $ext -Directory | Select-Object -First 1
    Remove-Item $cible -Recurse -Force -ErrorAction SilentlyContinue
    Move-Item $racine.FullName $cible
    Remove-Item $zip, $ext -Recurse -Force -ErrorAction SilentlyContinue
    if (Test-Path (Join-Path $cible "requirements.txt")) {
        & $Python -s -m pip install --disable-pip-version-check -q -r (Join-Path $cible "requirements.txt")
    }
    Bien "$($e.Nom) installé ($($e.Role))"
}

# --- 6. Les modèles -------------------------------------------------------------
Titre 6 "Télécharger les modèles (environ 40 Go)"
Info "C'est l'étape la plus longue. Si la connexion coupe, relance : le fichier reprend où il s'était arrêté."
if ($SansModeles) { Alerte "Option -SansModeles : je ne télécharge aucun modèle. Range-les toi-même dans ComfyUI\models." ; $Modeles = @() }
$n = 0
foreach ($m in $Modeles) {
    $n++
    $dir = Join-Path $Comfy "models\$($m.Dossier)"
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $f = Join-Path $dir $m.Nom
    $go = [math]::Round($m.Taille / 1GB, 1)
    if ((Test-Path $f) -and (Get-Item $f).Length -eq $m.Taille) { Bien "[$n/$($Modeles.Count)] $($m.Nom) déjà là"; continue }
    Info "[$n/$($Modeles.Count)] $($m.Role) : $($m.Nom) ($go Go)"
    Telecharger $m.Url "$f.partiel"
    if ((Get-Item "$f.partiel").Length -ne $m.Taille) { Stop-Installation "$($m.Nom) n'a pas la bonne taille. Relance pour reprendre le téléchargement." }
    if (-not $SansVerifier) {
        Info "      vérification de l'empreinte..."
        $h = (Get-FileHash "$f.partiel" -Algorithm SHA256).Hash.ToLower()
        if ($h -ne $m.Sha) { Remove-Item "$f.partiel" -Force; Stop-Installation "$($m.Nom) est abîmé (empreinte différente). Il est effacé, relance pour le retélécharger." }
    }
    Move-Item "$f.partiel" $f -Force
    Bien "$($m.Nom) prêt"
}

# --- 7. Le flux, les images, l'affichage --------------------------------------
Titre 7 "Copier le flux du tuto et régler l'affichage"
$User = Join-Path $Comfy "user\default"
$Flux = Join-Path $User "workflows\Nexus H3"
New-Item -ItemType Directory -Force -Path $Flux | Out-Null
Copy-Item (Join-Path $Kit "flux\*.json") $Flux -Force
$Entree = Join-Path $Comfy "input\Nexus H3"
New-Item -ItemType Directory -Force -Path $Entree | Out-Null
Copy-Item (Join-Path $Kit "References\*") $Entree -Force
Bien "Flux « 00 - Nexus H3 - Nouveau film » rangé dans ta bibliothèque ComfyUI"
Bien "Images de référence (tour, carte, personnage) copiées dans ComfyUI\input\Nexus H3"
# Nexus a besoin de l'affichage classique des nœuds pour défiler correctement
$reglages = Join-Path $User "comfy.settings.json"
$s = @{}
if (Test-Path $reglages) { try { (Get-Content $reglages -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $s[$_.Name] = $_.Value } } catch { } }
$s["Comfy.VueNodes.Enabled"] = $false
($s | ConvertTo-Json -Depth 10) | Set-Content -Path $reglages -Encoding UTF8
Bien "Affichage classique des nœuds activé"

# --- 8. L'IA qui écrit les textes ---------------------------------------------
Titre 8 "Brancher ton IA de texte (facultatif)"
Info "Nexus peut demander à une IA de texte d'écrire tes plans (boutons Enhance et Story)."
Info "Ce n'est pas obligatoire : tu peux tout écrire toi-même."
if (-not $IA) {
    $c = Choisir "Laquelle utilises-tu ?" @(
        "Ollama, sur ce PC",
        "LM Studio, sur ce PC",
        "Mon propre serveur (llama-swap, llama-server, une autre machine...)",
        "Aucune pour l'instant")
    $IA = @("ollama", "lmstudio", "serveur", "aucune")[$c - 1]
}
$llm = $null
switch ($IA) {
    "ollama" {
        if (-not $Adresse) { $Adresse = "http://127.0.0.1:11434" }
        $tags = Lire-Json "$Adresse/api/tags"
        if (-not $tags) { Alerte "Ollama ne répond pas sur $Adresse. Lance Ollama, puis relance l'installeur (il reprend ici)." }
        else {
            $noms = @($tags.models | ForEach-Object { $_.name })
            if (-not $Modele -and $noms.Count) { $Modele = $noms[(Choisir "Quel modèle ?" $noms) - 1] }
            $llm = @{ own_server = $true; url = $Adresse; own_model = $Modele }
            Info "Pense à donner à Ollama un contexte de 24576 ou plus pour Story (réglage Context length)."
        }
    }
    "lmstudio" {
        if (-not $Adresse) { $Adresse = "http://127.0.0.1:1234" }
        $liste = Lire-Json "$Adresse/v1/models"
        if (-not $liste) { Alerte "LM Studio ne répond pas sur $Adresse. Dans LM Studio, onglet Developer, démarre le serveur, puis relance l'installeur." }
        else {
            $noms = @($liste.data | ForEach-Object { $_.id })
            if (-not $Modele -and $noms.Count) { $Modele = $noms[(Choisir "Quel modèle ?" $noms) - 1] }
            $llm = @{ own_server = $true; url = $Adresse; own_model = $Modele }
        }
    }
    "serveur" {
        if (-not $Adresse) { $Adresse = Demander "Adresse de ton serveur (exemple http://192.168.1.20:8080)" "http://127.0.0.1:8080" }
        $Adresse = $Adresse.TrimEnd("/") -replace "/v1$", ""
        $liste = Lire-Json "$Adresse/v1/models" 8
        if (-not $liste) { Alerte "Le serveur ne répond pas sur $Adresse/v1/models. Je note quand même l'adresse ; vérifie-la ensuite dans Nexus, Enhancer, My own server." }
        $noms = @($liste.data | ForEach-Object { $_.id })
        if (-not $Modele) {
            if ($noms.Count) { $Modele = $noms[(Choisir "Quel modèle ?" $noms) - 1] }
            else { $Modele = Demander "Nom exact du modèle (vide = celui que le serveur a chargé)" "" }
        }
        $llm = @{ own_server = $true; url = $Adresse; own_model = $Modele }
    }
    default { Info "Aucune IA branchée. Tu pourras le faire plus tard dans Nexus : Enhancer, puis My own server." }
}
if ($llm) {
    $prefsDir = Join-Path $Comfy "user\h3_motion_context\nexus"
    New-Item -ItemType Directory -Force -Path $prefsDir | Out-Null
    $prefsFile = Join-Path $prefsDir "prefs.json"
    $p = @{}
    if (Test-Path $prefsFile) { try { (Get-Content $prefsFile -Raw | ConvertFrom-Json).PSObject.Properties | ForEach-Object { $p[$_.Name] = $_.Value } } catch { } }
    $p["llm"] = $llm
    ($p | ConvertTo-Json -Depth 10) | Set-Content -Path $prefsFile -Encoding UTF8
    Bien ("IA branchée : {0}, modèle « {1} »" -f $llm.url, $(if ($llm.own_model) { $llm.own_model } else { "celui chargé par le serveur" }))
    Info "Une clé d'accès (API key) ne s'écrit jamais ici : si ton serveur en demande une, tape-la dans Nexus."
}

# --- Fin ----------------------------------------------------------------------
$lanceur = Join-Path $Portable "run_nvidia_gpu.bat"
try {
    $sh = New-Object -ComObject WScript.Shell
    $lnk = $sh.CreateShortcut((Join-Path ([Environment]::GetFolderPath("Desktop")) "Nexus H3.lnk"))
    $lnk.TargetPath = $lanceur
    $lnk.WorkingDirectory = $Portable
    $lnk.Save()
    Bien "Raccourci « Nexus H3 » créé sur le bureau"
} catch { Alerte "Je n'ai pas pu créer le raccourci. Pour lancer ComfyUI : $lanceur" }

Write-Host ""
Write-Host "  C'est installé." -ForegroundColor Green
Info "Pour lancer : double-clic sur « Nexus H3 » sur le bureau. Une fenêtre noire s'ouvre, puis ton navigateur."
Info "Dans ComfyUI : clique sur le fond gris, appuie sur la touche W, cherche « Nouveau film »."
if (-not $SansLancer) {
    $r = if ($Questions) { Read-Host "  Lancer ComfyUI maintenant ? (O/N)" } else { "O" }
    if ($r.Trim().ToUpper() -ne "N") { Start-Process -FilePath $lanceur -WorkingDirectory $Portable }
}
