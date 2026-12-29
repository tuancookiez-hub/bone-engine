# Runs Blood 0.0.26 on Windows with Microsoft's build tools: powershell -File b.ps1 check | test | build editor.main --release -o editor.exe
# Blood is taken from the PATH. When it or LLVM lies elsewhere, say so in a file b.local.ps1 beside this one:
#   $Blood = 'D:\blood\bin'
#   $Llvm = 'D:\llvm'
$Words = $args
$Blood = $null; $Llvm = $null
if (Test-Path "$PSScriptRoot\b.local.ps1") { . "$PSScriptRoot\b.local.ps1" }
$where = "${env:ProgramFiles(x86)}\Microsoft Visual Studio\Installer\vswhere.exe"
$vs = if (Test-Path $where) { & $where -latest -products * -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath }
if ($vs) {
  cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul 2>&1 && set" | ForEach-Object {
    if ($_ -match '^(PATH|INCLUDE|LIB|LIBPATH|WindowsSdkDir|WindowsSDKVersion|VCToolsInstallDir)=(.*)$') { Set-Item "env:$($matches[1])" $matches[2] }
  }
}
if ($Llvm) { $env:PATH = "$Llvm\bin;$env:PATH"; $env:BLOOD_CC = "$Llvm\bin\clang.exe" }
if ($Blood) { $env:PATH = "$Blood;$env:PATH" }
Remove-Item env:BLOOD_STD_STORE -ErrorAction SilentlyContinue
Set-Location $PSScriptRoot
& blood @Words
exit $LASTEXITCODE
