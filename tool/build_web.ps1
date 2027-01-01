param(
    [switch]$SkipAnalyze
)

$ErrorActionPreference = 'Stop'
$projectRoot = Split-Path -Parent $PSScriptRoot
Set-Location $projectRoot

if (-not $SkipAnalyze) {
    Write-Host "Running flutter analyze..." -ForegroundColor Cyan
    flutter analyze
    if ($LASTEXITCODE -gt 1) {
        throw "flutter analyze failed with critical error ($LASTEXITCODE)."
    }
}

Write-Host "Building Flutter Web release..." -ForegroundColor Cyan
flutter build web --release
if ($LASTEXITCODE -ne 0) {
    throw "flutter build web --release failed."
}

$buildWeb = Join-Path $projectRoot 'build\web'
$versionJsonPath = Join-Path $buildWeb 'version.json'
$mainJsPath = Join-Path $buildWeb 'main.dart.js'
$swBuildPath = Join-Path $buildWeb 'sw.js'

$verObj = Get-Content $versionJsonPath -Raw | ConvertFrom-Json
$jsHash = (Get-FileHash -Algorithm SHA256 $mainJsPath).Hash.Substring(0, 10).ToLowerInvariant()
$buildId = "v$($verObj.version)-$($verObj.build_number)-$jsHash"

# Stamp build-specific cache version into build/web/sw.js so every new build triggers SW update cleanly
$swContent = Get-Content $swBuildPath -Raw
$swUpdated = [regex]::Replace(
    $swContent,
    "const CACHE_VERSION = '[^']+';",
    "const CACHE_VERSION = '$buildId';"
)
Set-Content -Path $swBuildPath -Value $swUpdated -Encoding UTF8

Write-Host "Built MyBible PWA successfully with cache version: $buildId" -ForegroundColor Green
Write-Host "Output directory: $buildWeb" -ForegroundColor Green
