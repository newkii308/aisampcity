$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$server = Join-Path $root 'server'
$zip = Join-Path $env:TEMP 'open.mp-win-x86.zip'
$runtimeZip = Join-Path $env:TEMP 'newlab-vc140.zip'
$runtime = Join-Path $env:TEMP 'newlab-vc140'

New-Item -ItemType Directory -Force -Path $server | Out-Null
Invoke-WebRequest -Uri 'https://github.com/openmultiplayer/open.mp/releases/latest/download/open.mp-win-x86.zip' -OutFile $zip
Expand-Archive -LiteralPath $zip -DestinationPath $server -Force
Remove-Item -LiteralPath $zip -Force
Invoke-WebRequest -Uri 'https://api.nuget.org/v3-flatcontainer/thinkgeo.dependency.microsoftvisualcruntime140/14.5.4/thinkgeo.dependency.microsoftvisualcruntime140.14.5.4.nupkg' -OutFile $runtimeZip
Expand-Archive -LiteralPath $runtimeZip -DestinationPath $runtime -Force
$native = Join-Path $runtime 'runtimes\\win-x86\\native'
Copy-Item (Join-Path $native 'vcruntime140.dll') (Join-Path $server 'Server\\vcruntime140.dll') -Force
Copy-Item (Join-Path $native 'msvcp140.dll') (Join-Path $server 'Server\\msvcp140.dll') -Force
Copy-Item (Join-Path $native 'vcruntime140.dll') (Join-Path $server 'Server\\qawno\\vcruntime140.dll') -Force
Copy-Item (Join-Path $native 'msvcp140.dll') (Join-Path $server 'Server\\qawno\\msvcp140.dll') -Force
Remove-Item -LiteralPath $runtimeZip -Force
Remove-Item -LiteralPath $runtime -Recurse -Force
Write-Host "open.mp installed to $server"
