# Runs the Blood toolchain with the LLVM and MSVC paths it needs, e.g. ./blood.ps1 test
$tools = Join-Path $env:LOCALAPPDATA 'Programs'
if (-not (Get-Command blood.exe -ErrorAction SilentlyContinue)) { $env:PATH = "$tools\Blood\bin;$env:PATH" }
if (-not (Get-Command clang.exe -ErrorAction SilentlyContinue)) {
    $llvm = Get-ChildItem $tools -Directory -Filter 'LLVM*' -ErrorAction SilentlyContinue | Sort-Object Name | Select-Object -Last 1
    if ($llvm) { $env:PATH = "$($llvm.FullName)\bin;$env:PATH" }
}
if (-not $env:VCToolsInstallDir) {
    $vc = Get-ChildItem "$env:ProgramFiles\Microsoft Visual Studio\*\*\VC\Tools\MSVC\*", "${env:ProgramFiles(x86)}\Microsoft Visual Studio\*\*\VC\Tools\MSVC\*" -Directory -ErrorAction SilentlyContinue |
        Where-Object { Test-Path "$($_.FullName)\lib\x64\msvcrt.lib" } | Sort-Object Name | Select-Object -Last 1
    if ($vc) { $env:VCToolsInstallDir = "$($vc.FullName)\" }
}
& blood.exe @args
exit $LASTEXITCODE
