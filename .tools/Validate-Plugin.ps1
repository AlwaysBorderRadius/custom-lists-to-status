# Validate-Plugin.ps1 — auditoría + staging de custom-list-mapper.
#
# Auditoría (siempre):
#   json version == code.js "loaded vX" == -Version (si se pasa)
#   manifestURI/payloadURI/icon apuntan al repo esperado (main)
#   isDevelopment == false (salvo -BetaLocal)
#   scopes == anilist+storage (sin unsafe)
#   README.md <-> README.es.md con nav cruzada
#   node --check code.js (si hay node)
#
# Staging (solo si pasa auditoría):
#   .dist/vN/{code.js, custom-list-mapper.json, README.md, README.es.md, icon.png}
#   + custom-list-mapper-vN.zip
#
#   powershell -ExecutionPolicy Bypass -File .tools/Validate-Plugin.ps1 [-Version 1.9.0] [-BetaLocal]
#
# -BetaLocal: empaquetado privado desde dev (sin exigir main/tag limpio).
#   Modo normal: exige rama main, working tree limpio y tag v<Version> en HEAD.

param(
    [string]$Version = "",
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
    throw "isDevelopment=true (release exige false; usa -BetaLocal para privada)"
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

# --- git precondiciones (modo normal) ---
$branch = (git branch --show-current).Trim()
$dirty = git status --porcelain
if (-not $BetaLocal) {
    if ($branch -ne "main") { throw "Not on main (on $branch). Usa -BetaLocal para beta privada." }
    if ($dirty) { throw "Working tree dirty. Commitea primero." }
    $headTags = git tag --points-at HEAD
    if ($headTags -notcontains "v$Version") {
        throw "Tag v$Version no está en HEAD (tags en HEAD: $($headTags -join ', ')). Merge + tag primero."
    }
}

# --- staging ---
$dist = Join-Path $RepoRoot ".dist\v$Version"
New-Item -ItemType Directory -Force -Path $dist | Out-Null
Copy-Item $CodePath (Join-Path $dist "code.js") -Force
Copy-Item $JsonPath (Join-Path $dist "custom-list-mapper.json") -Force
Copy-Item $ReadmeEn (Join-Path $dist "README.md") -Force
Copy-Item $ReadmeEs (Join-Path $dist "README.es.md") -Force
Copy-Item $IconPath (Join-Path $dist "icon.png") -Force

$zip = Join-Path $dist "custom-list-mapper-v$Version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Compress-Archive -Path "$dist\code.js", "$dist\custom-list-mapper.json", "$dist\README.md", "$dist\README.es.md", "$dist\icon.png" -DestinationPath $zip

Write-Host "OK v$Version -> $dist"
Write-Host "ZIP: $zip"
