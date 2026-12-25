# Menyalakan Firebase Emulator. Butuh JDK 21 atau lebih baru.
param([string]$Jdk = $env:JAVA_HOME)
if (-not $Jdk -or -not (Test-Path "$Jdk\bin\java.exe")) {
    Write-Error 'JDK tidak ditemukan. Contoh: .\tool\emulators.ps1 -Jdk "D:\jdk-21"'
    exit 1
}
$env:JAVA_HOME = $Jdk
$env:PATH = "$Jdk\bin;$env:PATH"
# Bawaannya 10 detik; laptop yang baru menyala bisa lebih lambat, lalu semua kiriman kuis gagal.
$env:FUNCTIONS_DISCOVERY_TIMEOUT = '90'
Set-Location "$PSScriptRoot\.."
npm run emulators
