param(
    [string]$B4ABuilder = $env:B4A_BUILDER,
    [string]$Project = (Join-Path $PSScriptRoot "..\RotorCalculator.b4a"),
    [ValidateSet("Build", "BuildBundle")]
    [string]$Task = "Build",
    [string]$AdditionalLibrariesFolder = (Join-Path $PSScriptRoot "..\Libraries"),
    [string]$KeyFile = $env:B4A_KEY_FILE,
    [string]$KeyPassword = $env:B4A_KEY_PASSWORD,
    [string]$KeyAlias = $env:B4A_KEY_ALIAS,
    [string]$Output = ""
)

$ErrorActionPreference = "Stop"
if (-not $KeyAlias) { $KeyAlias = "rotorcalculator" }

if (-not $B4ABuilder) {
    $candidatePaths = @(
        "C:\Program Files\Anywhere Software\B4A\B4ABuilder.exe",
        "C:\Program Files\Anywhere Software\Basic4android\B4ABuilder.exe",
        "C:\Program Files (x86)\Anywhere Software\Basic4android\B4ABuilder.exe"
    )
    foreach ($c in $candidatePaths) {
        if (Test-Path $c) {
            $B4ABuilder = $c
            break
        }
    }
}

if (-not $B4ABuilder -or -not (Test-Path $B4ABuilder)) {
    throw "B4ABuilder.exe não foi encontrado. Defina B4A_BUILDER ou use -B4ABuilder; a compilação não ocorreu."
}

$B4ABuilder = (Resolve-Path $B4ABuilder).Path
$ProjectPath = (Resolve-Path $Project).Path
$BaseFolder = Split-Path -Parent $ProjectPath

# B4A reads additional launcher resources from <project>\icon.
# Generate them before every full-tree build; staged release projects already carry them.
$SourceStoreIcon = Join-Path $BaseFolder "store\icon.png"
$SourceHeaderEmblem = Join-Path $BaseFolder "Files\icon_header.png"
$LauncherLegacyIcon = Join-Path $BaseFolder "icon\mipmap\ic_launcher.png"
if ((Test-Path -LiteralPath $SourceStoreIcon -PathType Leaf) -and
    (Test-Path -LiteralPath $SourceHeaderEmblem -PathType Leaf)) {
    & python (Join-Path $PSScriptRoot "prepare_launcher_icon.py") --root $BaseFolder
    if ($LASTEXITCODE -ne 0) { throw "Canonical launcher icon generation failed." }
    & python (Join-Path $PSScriptRoot "verify_launcher_icon.py") --root $BaseFolder
    if ($LASTEXITCODE -ne 0) { throw "Canonical launcher source verification failed." }
} elseif (-not (Test-Path -LiteralPath $LauncherLegacyIcon -PathType Leaf)) {
    throw "Android launcher icon resources missing in staged source: $LauncherLegacyIcon"
}

$DefaultIni = Join-Path $env:APPDATA "Anywhere Software\Basic4android\b4xV5.ini"
if (-not (Test-Path $DefaultIni)) {
    throw "B4A INI não foi encontrado em: $DefaultIni"
}

$BuildIni = Join-Path $env:TEMP ("b4a_build_rotor_" + $PID + ".ini")
$iniText = [IO.File]::ReadAllText($DefaultIni)

if ($iniText -match 'AdditionalLibrariesFolder=[^\r\n]*') {
    $iniText = $iniText -replace 'AdditionalLibrariesFolder=[^\r\n]*', ("AdditionalLibrariesFolder=" + $AdditionalLibrariesFolder)
} else {
    $iniText += [Environment]::NewLine + "AdditionalLibrariesFolder=" + $AdditionalLibrariesFolder + [Environment]::NewLine
}

$NoSign = $true
if ($KeyFile -and -not (Test-Path $KeyFile)) { throw "Arquivo de assinatura não encontrado. Confira B4A_KEY_FILE." }
if ($KeyFile -and (Test-Path $KeyFile)) {
    if (-not $KeyPassword) { throw "B4A_KEY_PASSWORD is required for a signed build." }
    $NoSign = $false
    $resolvedKey = (Resolve-Path $KeyFile).Path
    if ($iniText -match 'SignKeyFile=[^\r\n]*') {
        $iniText = $iniText -replace 'SignKeyFile=[^\r\n]*', ("SignKeyFile=" + $resolvedKey)
    } else {
        $iniText += [Environment]::NewLine + "SignKeyFile=" + $resolvedKey + [Environment]::NewLine
    }
    if ($KeyPassword) {
        if ($iniText -match 'SignKeyPassword=[^\r\n]*') {
            $iniText = $iniText -replace 'SignKeyPassword=[^\r\n]*', ("SignKeyPassword=" + $KeyPassword)
        } else {
            $iniText += "SignKeyPassword=" + $KeyPassword + [Environment]::NewLine
        }
    }
    if ($KeyAlias) {
        if ($iniText -match 'SignKeyAlias=[^\r\n]*') {
            $iniText = $iniText -replace 'SignKeyAlias=[^\r\n]*', ("SignKeyAlias=" + $KeyAlias)
        } else {
            $iniText += "SignKeyAlias=" + $KeyAlias + [Environment]::NewLine
        }
    }
}

[IO.File]::WriteAllText($BuildIni, $iniText, [Text.Encoding]::UTF8)

$ObjectsDir = Join-Path $BaseFolder "Objects"
if (Test-Path $ObjectsDir) {
    attrib -R /S /D (Join-Path $ObjectsDir "*") *> $null
}

try {
    $NoSignArg = if ($NoSign) { "True" } else { "False" }
    Push-Location $BaseFolder
    try {
        $buildArgs = @("-Task=$Task", "-NoSign=$NoSignArg", "-ShowWarnings=True", "-INI=$BuildIni")
        if ($Output) { $buildArgs += "-Output=$Output" }
        & $B4ABuilder @buildArgs
        if ($LASTEXITCODE -ne 0) {
            throw "B4A build falhou com código de saída $LASTEXITCODE."
        }
        Write-Host "Compilação concluída com sucesso!" -ForegroundColor Green
    }
    finally {
        Pop-Location
    }
}
finally {
    Remove-Item -LiteralPath $BuildIni -ErrorAction SilentlyContinue
}
