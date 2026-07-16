$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
& (Join-Path $PSScriptRoot 'build.ps1')
Copy-Item (Join-Path $root 'server.cfg') (Join-Path $root 'server\\Server\\server.cfg') -Force
Push-Location (Join-Path $root 'server\\Server')
try {
    & .\\omp-server.exe
}
finally {
    Pop-Location
}
