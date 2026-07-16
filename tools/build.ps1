$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$compiler = Join-Path $root 'server\\Server\\qawno\\pawncc.exe'
if (-not (Test-Path $compiler)) { $compiler = Join-Path $root 'server\\qawno\\pawncc.exe' }
if (-not (Test-Path $compiler)) { throw 'open.mp compiler not found. Run tools\\setup-openmp.ps1 first.' }

function Test-AmxUsesUtf8Thai {
    param([byte[]]$Bytes)
    # UTF-8 Thai commonly starts with E0 B8/E0 B9; TIS-620 stores one byte per character.
    $utf8Probe = [System.Text.Encoding]::UTF8.GetBytes('ตั้ง')
    for ($i = 0; $i -le $Bytes.Length - $utf8Probe.Length; $i++) {
        $match = $true
        for ($j = 0; $j -lt $utf8Probe.Length; $j++) {
            if ($Bytes[$i + $j] -ne $utf8Probe[$j]) { $match = $false; break }
        }
        if ($match) { return $true }
    }
    return $false
}

# SA-MP / Thunder SAMP expect Thai in Windows-874 (TIS-620). Keep sources in UTF-8,
# convert only in a temp build tree, and compile with codepage 874.
$staging = Join-Path ([System.IO.Path]::GetTempPath()) ('newlab-pawn-' + [guid]::NewGuid())
$amxPath = Join-Path $root 'server\\Server\\gamemodes\\newlab_living_city.amx'
$includePath = Join-Path $root 'server\\Server\\qawno\\include'
try {
    New-Item -ItemType Directory -Path $staging | Out-Null
    Copy-Item (Join-Path $root 'gamemodes') (Join-Path $staging 'gamemodes') -Recurse
    Copy-Item (Join-Path $root 'modules') (Join-Path $staging 'modules') -Recurse

    $utf8 = [System.Text.UTF8Encoding]::new($false)
    $thai = [System.Text.Encoding]::GetEncoding(874)
    Get-ChildItem -Path $staging -Recurse -Filter '*.pwn' | ForEach-Object {
        $source = [System.IO.File]::ReadAllText($_.FullName, $utf8)
        if ($source.Length -gt 0 -and [int][char]$source[0] -eq 0xFEFF) {
            $source = $source.Substring(1)
        }
        [System.IO.File]::WriteAllText($_.FullName, $source, $thai)
    }

    & $compiler `
        (Join-Path $staging 'gamemodes\\newlab_living_city.pwn') `
        "-i$includePath\\" `
        "-o$amxPath"
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

    if (-not (Test-Path $amxPath)) { throw "Build failed: $amxPath was not created." }
    $amxBytes = [System.IO.File]::ReadAllBytes($amxPath)
    if (Test-AmxUsesUtf8Thai -Bytes $amxBytes) {
        throw 'Thai encoding check failed: AMX still contains UTF-8 text. Use tools\\build.ps1 instead of compiling UTF-8 sources directly in qawno.'
    }

    Write-Host 'Build OK: Thai strings encoded as Windows-874 (TIS-620) for SA-MP / Thunder SAMP.'
}
finally {
    if (Test-Path $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
}
