# Installateur / desinstallateur de la traduction francaise de Conbunn Cardboard (Windows).
# Usage : Traduction-Francaise.bat [install|uninstall|status] [--path DOSSIER_DATA]
# Sans argument : menu interactif.
$ErrorActionPreference = 'Stop'

$ScriptDir  = Split-Path -Parent $MyInvocation.MyCommand.Path
$ModDir     = Join-Path $ScriptDir 'mod'
$ModFiles   = @('level0', 'level1', 'sharedassets1.assets')
$BackupName = '_Backup_FR_Orig'
$GameRel    = 'steamapps\common\Conbunn Cardboard\ConbunnCardboard_Data'
$SavePath   = Join-Path $env:USERPROFILE 'AppData\LocalLow\Keiby\ConbunnCardboard\SaveFile.es3'

function Say([string]$Text) { Write-Host $Text }
function Err([string]$Text) { [Console]::Error.WriteLine($Text) }

function Test-DataDir([string]$Dir) {
    if (-not $Dir) { return $false }
    if (-not (Test-Path -LiteralPath (Join-Path $Dir 'Managed') -PathType Container)) { return $false }
    foreach ($f in $ModFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $Dir $f) -PathType Leaf)) { return $false }
    }
    return $true
}

function Find-Game {
    $roots = New-Object System.Collections.Generic.List[string]
    foreach ($key in @('HKCU:\Software\Valve\Steam', 'HKLM:\SOFTWARE\WOW6432Node\Valve\Steam', 'HKLM:\SOFTWARE\Valve\Steam')) {
        if (Test-Path $key) {
            $props = Get-ItemProperty $key
            if ($props.SteamPath)   { $roots.Add($props.SteamPath) }
            if ($props.InstallPath) { $roots.Add($props.InstallPath) }
        }
    }
    foreach ($var in @('ProgramFiles(x86)', 'ProgramFiles')) {
        $base = [Environment]::GetEnvironmentVariable($var)
        if ($base) { $roots.Add((Join-Path $base 'Steam')) }
    }

    $libraries = New-Object System.Collections.Generic.List[string]
    foreach ($root in $roots) {
        if ($libraries -notcontains $root) { $libraries.Add($root) }
        $vdf = Join-Path $root 'steamapps\libraryfolders.vdf'
        if (Test-Path $vdf) {
            foreach ($line in Get-Content -LiteralPath $vdf) {
                if ($line -match '"path"\s+"([^"]+)"') {
                    $lib = $Matches[1].Replace('\\', '\')
                    if ($libraries -notcontains $lib) { $libraries.Add($lib) }
                }
            }
        }
    }

    foreach ($lib in $libraries) {
        $candidate = Join-Path $lib $GameRel
        if (Test-DataDir $candidate) { return $candidate }
    }
    return $null
}

function Resolve-Data([string]$Custom) {
    if ($Custom) { return $Custom }
    return (Find-Game)
}

function Test-Payload {
    foreach ($f in $ModFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $ModDir $f) -PathType Leaf)) {
            Err "Fichier du mod manquant : $(Join-Path $ModDir $f)"
            return $false
        }
    }
    return $true
}

function Test-GameRunning {
    $proc = Get-Process -Name 'ConbunnCardboard' -ErrorAction SilentlyContinue
    return ($null -ne $proc)
}

function Test-SameFile([string]$A, [string]$B) {
    $ha = (Get-FileHash -LiteralPath $A -Algorithm SHA256).Hash
    $hb = (Get-FileHash -LiteralPath $B -Algorithm SHA256).Hash
    return ($ha -eq $hb)
}

function Get-SavedLanguage {
    if (-not (Test-Path -LiteralPath $SavePath -PathType Leaf)) { return $null }
    $raw = [IO.File]::ReadAllText($SavePath, [Text.Encoding]::UTF8)
    $m = [regex]::Match($raw, '"G_configLanguage"\s*:\s*\{[^}]*?"value"\s*:\s*(\d+)')
    if ($m.Success) { return [int]$m.Groups[1].Value }
    return $null
}

# $Lang = 2 : francais (installe), 1 : anglais (desinstalle)
function Set-SaveLanguage([int]$Lang) {
    $saveDir = Split-Path -Parent $SavePath
    if (-not (Test-Path -LiteralPath $saveDir -PathType Container)) {
        if ($Lang -eq 2) {
            Say "Sauvegarde du jeu pas encore creee : au premier lancement, choisis Francais dans Options > Langue."
        }
        return
    }
    $exists = Test-Path -LiteralPath $SavePath -PathType Leaf
    if (-not $exists -and $Lang -eq 1) { return }

    $rx = [regex]'("G_configLanguage"\s*:\s*\{[^}]*?"value"\s*:\s*)(\d+)'
    if ($exists) {
        $raw = [IO.File]::ReadAllText($SavePath, [Text.Encoding]::UTF8)
        $m = $rx.Match($raw)
        if ($m.Success) {
            if ($Lang -eq 1 -and $m.Groups[2].Value -ne '2') { return }
            $new = $raw.Substring(0, $m.Index) + $m.Groups[1].Value + $Lang + $raw.Substring($m.Index + $m.Length)
        } elseif ($Lang -eq 2) {
            $new = (@('{', "`t`"G_configLanguage`" : {", "`t`t`"__type`" : `"int`",", "`t`t`"value`" : 2", "`t}", '}') -join "`r`n") + "`r`n"
        } else {
            return
        }
    } else {
        $new = (@('{', "`t`"G_configLanguage`" : {", "`t`t`"__type`" : `"int`",", "`t`t`"value`" : 2", "`t}", '}') -join "`r`n") + "`r`n"
    }

    if ($Lang -eq 2) {
        $rx2 = [regex]'("G_firstTimeOpen"\s*:\s*\{[^}]*?"value"\s*:\s*)(true|false)'
        $m2 = $rx2.Match($new)
        if ($m2.Success) {
            $new = $new.Substring(0, $m2.Index) + $m2.Groups[1].Value + 'false' + $new.Substring($m2.Index + $m2.Length)
        } else {
            $i = $new.LastIndexOf('}')
            if ($i -ge 0) {
                $body = $new.Substring(0, $i).TrimEnd()
                if (-not $body.EndsWith(',')) { $body += ',' }
                $new = $body + "`r`n`t`"G_firstTimeOpen`" : {`r`n`t`t`"__type`" : `"bool`",`r`n`t`t`"value`" : false`r`n`t}`r`n}`r`n"
            }
        }
    }

    if ($exists -and $new -eq $raw) {
        if ($Lang -eq 2) { Say "Langue du jeu deja reglee sur Francais." }
        return
    }
    if ($exists -and -not (Test-Path -LiteralPath ($SavePath + '.avant-mod') -PathType Leaf)) {
        Copy-Item -LiteralPath $SavePath -Destination ($SavePath + '.avant-mod') -Force
    }
    $enc = New-Object System.Text.UTF8Encoding($false)
    [IO.File]::WriteAllText($SavePath, $new, $enc)
    if ($Lang -eq 2) { Say "Langue du jeu reglee sur Francais." } else { Say "Langue du jeu remise sur English." }
}

function Do-Install([string]$Data) {
    if (-not (Test-Payload)) { return $false }
    if (Test-GameRunning) {
        Err "Le jeu est lance. Ferme Conbunn Cardboard puis relance l'installation."
        return $false
    }
    if (-not (Test-DataDir $Data)) {
        Err "Dossier du jeu invalide : $Data"
        Err "Attendu : ...\Conbunn Cardboard\ConbunnCardboard_Data (avec level0, level1, sharedassets1.assets, Managed)."
        return $false
    }
    $backup = Join-Path $Data $BackupName
    if (Test-Path -LiteralPath $backup -PathType Container) {
        foreach ($f in $ModFiles) {
            if (-not (Test-Path -LiteralPath (Join-Path $backup $f) -PathType Leaf)) {
                Err "Sauvegarde d'origine incomplete dans $backup : sauvegarde le fichier manquant ($f) ou repare le jeu dans Steam (Verifier l'integrite des fichiers)."
                return $false
            }
        }
    } else {
        try {
            New-Item -ItemType Directory -Path $backup -Force | Out-Null
        } catch {
            Err "Creation du dossier de sauvegarde impossible : $backup ($($_.Exception.Message))"
            return $false
        }
        foreach ($f in $ModFiles) {
            $src = Join-Path $Data $f
            $dst = Join-Path $backup $f
            try {
                Copy-Item -LiteralPath $src -Destination $dst -Force
            } catch {
                Err "Sauvegarde impossible : $f ($($_.Exception.Message))"
                return $false
            }
            if (-not (Test-SameFile $src $dst)) {
                Err "Verification de la sauvegarde echouee : $f"
                return $false
            }
        }
    }
    foreach ($f in $ModFiles) {
        $src = Join-Path $ModDir $f
        $dst = Join-Path $Data $f
        try {
            Copy-Item -LiteralPath $src -Destination $dst -Force
        } catch {
            Err "Copie impossible : $f ($($_.Exception.Message))"
            return $false
        }
        if (-not (Test-SameFile $src $dst)) {
            Err "Verification echouee apres copie : $f"
            return $false
        }
    }
    Say "Traduction francaise installee dans : $Data"
    Say "Fichiers d'origine sauvegardes dans : $backup"
    Set-SaveLanguage 2
    Say "Lance le jeu. S'il n'est pas deja en francais : Options > Langue > Francais (troisieme choix)."
    return $true
}

function Do-Uninstall([string]$Data) {
    if (Test-GameRunning) {
        Err "Le jeu est lance. Ferme Conbunn Cardboard puis relance la desinstallation."
        return $false
    }
    if (-not (Test-Path -LiteralPath $Data -PathType Container)) {
        Err "Dossier introuvable : $Data"
        return $false
    }
    $backup = Join-Path $Data $BackupName
    if (-not (Test-Path -LiteralPath $backup -PathType Container)) {
        Err "Sauvegarde d'origine introuvable : $backup"
        Err "Pour restaurer le jeu : Steam > Conbunn Cardboard > Proprietes > Fichiers installes > Verifier l'integrite des fichiers du jeu."
        return $false
    }
    foreach ($f in $ModFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $backup $f) -PathType Leaf)) {
            Err "Fichier d'origine manquant dans la sauvegarde : $(Join-Path $backup $f)"
            Err "Pour restaurer le jeu : Steam > Conbunn Cardboard > Proprietes > Fichiers installes > Verifier l'integrite des fichiers du jeu."
            return $false
        }
    }
    $restored = 0
    foreach ($f in $ModFiles) {
        $src = Join-Path $backup $f
        $dst = Join-Path $Data $f
        try {
            Copy-Item -LiteralPath $src -Destination $dst -Force
        } catch {
            Err "Restauration impossible : $f ($($_.Exception.Message))"
            return $false
        }
        if (-not (Test-SameFile $src $dst)) {
            Err "Verification echouee apres restauration : $f"
            return $false
        }
        $restored++
    }
    foreach ($f in $ModFiles) {
        Remove-Item -LiteralPath (Join-Path $backup $f) -Force
    }
    Remove-Item -LiteralPath $backup -Force -ErrorAction SilentlyContinue
    Say "Traduction francaise desinstallee ($restored fichier(s) d'origine restaure(s))."
    Set-SaveLanguage 1
    Say "Le jeu est revenu a son etat d'origine (anglais)."
    return $true
}

function Do-Status([string]$Data) {
    if (-not (Test-Path -LiteralPath $Data -PathType Container)) {
        Err "Dossier introuvable : $Data"
        return $false
    }
    $backup = Join-Path $Data $BackupName
    Say "Dossier : $Data"
    foreach ($f in $ModFiles) {
        $target = Join-Path $Data $f
        $bak = Join-Path $backup $f
        if (-not (Test-Path -LiteralPath $target -PathType Leaf)) {
            $state = 'absent'
        } elseif (Test-SameFile (Join-Path $ModDir $f) $target) {
            $state = 'installe (identique au mod)'
        } elseif ((Test-Path -LiteralPath $bak -PathType Leaf) -and (Test-SameFile $bak $target)) {
            $state = 'original (mod non installe)'
        } else {
            $state = 'different du mod (original, ou jeu mis a jour)'
        }
        Say ("  {0,-24} {1}" -f $f, $state)
    }
    $backupOk = $true
    foreach ($f in $ModFiles) {
        if (-not (Test-Path -LiteralPath (Join-Path $backup $f) -PathType Leaf)) { $backupOk = $false }
    }
    if ($backupOk) { Say "Sauvegarde d'origine : presente ($backup)" } else { Say "Sauvegarde d'origine : absente" }
    $lang = Get-SavedLanguage
    switch ($lang) {
        0 { Say "Langue enregistree : 0 (Espanol)" }
        1 { Say "Langue enregistree : 1 (English)" }
        2 { Say "Langue enregistree : 2 (Francais avec le mod / Japonais sans le mod)" }
        default { Say "Langue enregistree : ?" }
    }
    return $true
}

function Show-Usage {
    Say "Usage : Traduction-Francaise.bat [install|uninstall|status] [--path DOSSIER_DATA]"
    Say "Sans argument : menu interactif."
    Say "DOSSIER_DATA = ...\Conbunn Cardboard\ConbunnCardboard_Data (detecte automatiquement sinon)."
}

$action = ''
$customPath = ''
$i = 0
while ($i -lt $args.Count) {
    $a = [string]$args[$i]
    switch ($a) {
        'install'   { $action = $a }
        'uninstall' { $action = $a }
        'status'    { $action = $a }
        '--path' {
            $i++
            if ($i -ge $args.Count) { Err "--path attend un dossier"; exit 2 }
            $customPath = [string]$args[$i]
        }
        default { Err "Option inconnue : $a"; Show-Usage; exit 2 }
    }
    $i++
}

$data = Resolve-Data $customPath
if (-not $data) {
    if ($action) {
        Err "Jeu introuvable automatiquement. Relance avec --path DOSSIER_DATA."
        exit 1
    }
    Err "Jeu introuvable automatiquement."
    $customPath = Read-Host "Chemin du dossier ConbunnCardboard_Data"
    $data = Resolve-Data $customPath
    if (-not $data -or -not (Test-Path -LiteralPath $data -PathType Container)) {
        Err "Dossier invalide."
        exit 1
    }
}

if (-not $action) {
    Say "=== Conbunn Cardboard - traduction francaise ==="
    Say "Dossier : $data"
    Say "  1) Installer"
    Say "  2) Desinstaller"
    Say "  3) Etat"
    $choice = Read-Host "Choix [1-3]"
    switch ($choice) {
        '1' { $action = 'install' }
        '2' { $action = 'uninstall' }
        '3' { $action = 'status' }
        default { Err "Choix invalide."; exit 2 }
    }
}

switch ($action) {
    'install'   { if (-not (Do-Install $data))   { exit 1 } }
    'uninstall' { if (-not (Do-Uninstall $data)) { exit 1 } }
    'status'    { if (-not (Do-Status $data))    { exit 1 } }
}
exit 0
