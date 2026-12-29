# Builds a game anew whenever its code is saved, and lets the new version go on where the old one was: games/live.blood
#   powershell -File tools/live.ps1 example_hello.main examples/hello
param([Parameter(Mandatory)][string]$Entry, [Parameter(Mandatory)][string]$Folder)
$root = Split-Path $PSScriptRoot
Set-Location $root
$to = "$root/out/live"
New-Item -ItemType Directory -Force $to | Out-Null
Remove-Item "$to/*" -Force -ErrorAction SilentlyContinue
$env:BONE_LIVE = $to
function Stamp { (Get-ChildItem $Folder, 'games' -Recurse -Filter *.blood | Measure-Object -Property LastWriteTimeUtc -Maximum).Maximum }
function Build($n) {
  Write-Host "Building..."
  $words = & powershell -NoProfile -ExecutionPolicy Bypass -File "$root/b.ps1" build $Entry -o "$to/live$n.exe" 2>&1
  if ($LASTEXITCODE -ne 0) { $words | Write-Host; Write-Host 'The old version runs on.'; return $false }
  return $true
}
$n = 0
$stamp = Stamp
if (-not (Build $n)) { exit 1 }
$game = Start-Process "$to/live$n.exe" -PassThru
Write-Host 'Running. Save the code to see the change; close the game to end.'
while (-not $game.HasExited) {
  Start-Sleep -Milliseconds 300
  $now = Stamp
  if ($now -eq $stamp) { continue }
  $stamp = $now
  if (-not (Build ($n + 1))) { continue }
  Set-Content "$to/next.txt" 'ready'
  # A game that does not know of this is closed, and begins anew.
  if (-not $game.WaitForExit(3000)) { [void]$game.CloseMainWindow(); if (-not $game.WaitForExit(3000)) { $game.Kill(); $game.WaitForExit() } }
  Remove-Item "$to/next.txt", "$to/live$n.exe" -Force -ErrorAction SilentlyContinue
  $n++
  $game = Start-Process "$to/live$n.exe" -PassThru
}
