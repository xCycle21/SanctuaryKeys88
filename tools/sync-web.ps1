param(
  [string]$Root = (Resolve-Path (Join-Path $PSScriptRoot "..")).Path
)

$srcDir = Join-Path $Root "01-PWA-Web-App"
$srcIndex = Join-Path $srcDir "index.html"
$srcManifest = Join-Path $srcDir "manifest.json"
$srcIcons = Join-Path $srcDir "icons"

$targets = @(
  (Join-Path $Root "02-Windows-EXE-Desktop\app"),
  (Join-Path $Root "03-iOS-IPA-App\capacitor-ios\www"),
  (Join-Path $Root "04-Android-APK-App\www")
)

foreach ($dest in $targets) {
  if (-not (Test-Path $dest)) {
    New-Item -ItemType Directory -Force -Path $dest | Out-Null
  }
  Copy-Item -Force $srcIndex (Join-Path $dest "index.html")
  if (Test-Path $srcManifest) {
    Copy-Item -Force $srcManifest (Join-Path $dest "manifest.json")
  }
  if (Test-Path $srcIcons) {
    $destIcons = Join-Path $dest "icons"
    if (-not (Test-Path $destIcons)) {
      New-Item -ItemType Directory -Force -Path $destIcons | Out-Null
    }
    Copy-Item -Force (Join-Path $srcIcons "*") $destIcons -Recurse
  }
}

$allFiles = @($srcIndex) + ($targets | ForEach-Object { Join-Path $_ "index.html" })
Get-FileHash $allFiles -Algorithm SHA256 | Select-Object Hash, Path | Format-Table -AutoSize
