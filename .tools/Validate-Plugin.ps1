# Validate-Plugin.ps1 — auditoría de custom-list-mapper (sin artefactos).
#
# Este repo no genera distribuibles: la instalación sigue vía manifest raw
# `main` y las copias seguras son los tags. El script solo audita.
#
# Auditoría (siempre):
#   json version == code.js "loaded vX" == -Version (si se pasa)
#   manifestURI/payloadURI/icon apuntan al repo esperado (main)
#   isDevelopment == false (salvo -BetaLocal)
#   scopes == anilist+storage (sin unsafe)
#   README.md <-> README.es.md con nav cruzada
#   node --check code.js (si hay node)
#
#   powershell -ExecutionPolicy Bypass -File .tools/Validate-Plugin.ps1 [-Version 1.9.0] [-AuditOnly] [-BetaLocal]
#
# -AuditOnly: solo auditoría de ficheros (sin precondiciones git). Es el modo
#   que usa /release en el paso 0 (corre en dev, antes del merge).
# -BetaLocal: salta las precondiciones git (audita el working tree tal cual).
#   Modo normal (sin flags): exige rama main, working tree limpio y tag
#   v<Version> en HEAD. Es la verificación post-merge.

param(
    [string]$Version = "",
    [switch]$AuditOnly,
    [switch]$BetaLocal
)

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

$JsonPath = Join-Path $RepoRoot "custom-list-mapper.json"
$CodePath = Join-Path $RepoRoot "code.js"
$ReadmeEn = Join-Path $RepoRoot "README.md"
$ReadmeEs = Join-Path $RepoRoot "README.es.md"
$IconPath = Join-Path $RepoRoot "icon.png"

foreach ($p in @($JsonPath, $CodePath, $ReadmeEn, $ReadmeEs, $IconPath)) {
    if (-not (Test-Path $p)) { throw "Falta fichero: $p" }
}

# --- manifest ---
$manifest = Get-Content $JsonPath -Raw | ConvertFrom-Json
$JsonVersion = [string]$manifest.version
if ([string]::IsNullOrWhiteSpace($JsonVersion)) { throw "manifest version vacía" }

# --- code.js header ---
$m = Select-String -Path $CodePath -Pattern 'loaded v([0-9]+\.[0-9]+\.[0-9]+)' | Select-Object -First 1
if (-not $m) { throw "No se encontró 'loaded vX.Y.Z' en code.js" }
$CodeVersion = $m.Matches[0].Groups[1].Value

if ($JsonVersion -ne $CodeVersion) {
    throw "Version mismatch: json=$JsonVersion code.js=$CodeVersion"
}

if ([string]::IsNullOrWhiteSpace($Version)) { $Version = $JsonVersion }
$Version = $Version.TrimStart('v','V')
if ($Version -ne $JsonVersion) { throw "Version $Version != manifest $JsonVersion" }

# --- URLs / flags ---
$expectedRepo = "AlwaysBorderRadius/custom-lists-to-status"
foreach ($field in @("manifestURI", "payloadURI")) {
    $u = [string]$manifest.$field
    if ($u -notlike "*$expectedRepo*") { throw "$field no apunta al repo esperado: $u" }
    if ($u -notlike "*/main/*" -and $u -notlike "*/releases/download/*") {
        Write-Warning "$field con rama inesperada: $u"
    }
}
$icon = [string]$manifest.icon
if ($icon -notlike "*$expectedRepo*") { throw "icon no apunta al repo esperado: $icon" }
if ($manifest.isDevelopment -eq $true -and -not $BetaLocal) {
    throw "isDevelopment=true (release exige false)"
}
$scopes = @($manifest.plugin.permissions.scopes | Sort-Object)
if (($scopes -join ",") -ne "anilist,storage") {
    throw "scopes inesperados: $($scopes -join ',') (se esperan anilist,storage)"
}

# --- READMEs cross-links ---
$en = Get-Content $ReadmeEn -Raw
$es = Get-Content $ReadmeEs -Raw
if ($en -notlike "*README.es.md*") { throw "README.md sin link a README.es.md" }
if ($es -notlike "*README.md*") { throw "README.es.md sin link a README.md" }

# --- node syntax check ---
$node = Get-Command node -ErrorAction SilentlyContinue
if ($node) {
    & node --check $CodePath
    if ($LASTEXITCODE -ne 0) { throw "node --check falló" }
} else {
    Write-Warning "node no encontrado, salto --check"
}

# --- git precondiciones (modo normal; se saltan con -AuditOnly o -BetaLocal) ---
$branch = (git branch --show-current).Trim()
$dirty = git status --porcelain
if (-not $AuditOnly -and -not $BetaLocal) {
    if ($branch -ne "main") { throw "Not on main (on $branch). Usa -AuditOnly para auditar en dev o -BetaLocal para saltar precondiciones." }
    if ($dirty) { throw "Working tree dirty. Commitea primero." }
    $headTags = git tag --points-at HEAD
    if ($headTags -notcontains "v$Version") {
        throw "Tag v$Version no está en HEAD (tags en HEAD: $($headTags -join ', ')). Merge + tag primero."
    }
}

Write-Host "OK v$Version (auditoría superada, sin artefactos: la distribución sigue vía manifest raw main)"
