# A game for the browser, on Windows: powershell -File web/build.ps1 examples/hello
# The folder out/web/NAME/page is then what a web server gives out. To look at it: python -m http.server -d out/web/hello/page
param([Parameter(Mandatory)][string]$Game)
$root = Split-Path $PSScriptRoot
$to = (& python "$PSScriptRoot/app.py" $Game | Select-Object -Last 1)
if ($LASTEXITCODE -ne 0 -or -not $to) { exit 1 }
Copy-Item "$root/b.ps1" "$to/b.ps1"
if (Test-Path "$root/b.local.ps1") { Copy-Item "$root/b.local.ps1" "$to/b.local.ps1" }
& powershell -NoProfile -ExecutionPolicy Bypass -File "$to/b.ps1" pkg lock | Out-Null
& powershell -NoProfile -ExecutionPolicy Bypass -File "$to/b.ps1" build door --release --emit cdylib --target wasm32-unknown-unknown -o game.wasm
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
Move-Item "$to/game.wasm" "$to/page/game.wasm" -Force
Write-Output "$to/page"
