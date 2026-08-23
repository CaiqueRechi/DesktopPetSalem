$repositoryRoot = Resolve-Path (Join-Path $PSScriptRoot "..\..")
$versionPath = Join-Path $repositoryRoot "VERSION"
$projectPath = Join-Path $repositoryRoot "project.godot"

$version = (Get-Content -Raw -LiteralPath $versionPath -ErrorAction Stop).Trim()
$semanticVersionPattern = '^(0|[1-9]\d*)\.(0|[1-9]\d*)\.(0|[1-9]\d*)(?:-[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?(?:\+[0-9A-Za-z-]+(?:\.[0-9A-Za-z-]+)*)?$'
if ($version -notmatch $semanticVersionPattern) {
    throw "VERSION must contain a valid Semantic Version: $version"
}

$projectSettings = Get-Content -Raw -LiteralPath $projectPath -ErrorAction Stop
$projectVersion = [regex]::Match($projectSettings, '(?m)^config/version="([^"]+)"\r?$')
if (-not $projectVersion.Success) {
    throw "project.godot must define application/config/version."
}

if ($projectVersion.Groups[1].Value -ne $version) {
    throw "VERSION ($version) does not match project.godot ($($projectVersion.Groups[1].Value))."
}

Write-Host "Validated Salem version $version."
