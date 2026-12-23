# Run Jellyfin in this console. No service, autostart, or power changes.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'HomeMedia'
$server = Join-Path $root 'server'
$data = Join-Path $root 'data'
$exe = Join-Path $server 'jellyfin.exe'
if (!(Test-Path -LiteralPath $exe -PathType Leaf)) { throw "Missing $exe" }
if (Get-Process -Name jellyfin -ErrorAction SilentlyContinue | Where-Object Path -eq $exe) {
    Write-Output 'Jellyfin is already running.'
    return
}
if (Get-NetTCPConnection -LocalPort 8096 -State Listen -ErrorAction SilentlyContinue) {
    throw 'Another program is using TCP 8096. No process was stopped.'
}
if (!(Test-Path -LiteralPath "$data\config\network.xml")) {
    throw 'First configure local-only networking. See README.md.'
}
[xml]$network = Get-Content -LiteralPath "$data\config\network.xml" -Raw
if ($network.NetworkConfiguration.EnableRemoteAccess -ne 'false' -or
    $network.NetworkConfiguration.EnableUPnP -ne 'false') {
    throw 'Check the local-only network settings before starting.'
}
Push-Location $server
try {
    & $exe --datadir $data --webdir "$server\jellyfin-web" --ffmpeg "$server\ffmpeg.exe"
    if ($LASTEXITCODE -ne 0) { throw "Jellyfin exited with code $LASTEXITCODE" }
} finally {
    Pop-Location
}
