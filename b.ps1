# Runs Blood 0.0.25 with this PC's compiler tools: pwsh -File b.ps1 check | build bench.main -o out/bench.exe
$Words = $args
$vs = 'C:\Program Files (x86)\Microsoft Visual Studio\2022\BuildTools'
cmd /c "`"$vs\VC\Auxiliary\Build\vcvars64.bat`" >nul 2>&1 && set" | ForEach-Object {
  if ($_ -match '^(PATH|INCLUDE|LIB|LIBPATH|WindowsSdkDir|WindowsSDKVersion|VCToolsInstallDir)=(.*)$') { Set-Item "env:$($matches[1])" $matches[2] }
}
$L = (Get-ChildItem 'E:\blood-tools\llvm' -Directory | Select-Object -First 1).FullName
$env:PATH = "E:\blood-tools\blood-0.0.25\x\bin;$L\bin;$env:PATH"
$env:BLOOD_CC = "$L\bin\clang.exe"
Remove-Item env:BLOOD_STD_STORE -ErrorAction SilentlyContinue
Set-Location $PSScriptRoot
& blood @Words
exit $LASTEXITCODE
