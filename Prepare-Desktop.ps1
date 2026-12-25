# First run only. Use a regular Windows PowerShell window.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'HomeMedia'
$server = Join-Path $root 'server'
foreach ($file in 'jellyfin.exe','ffmpeg.exe','ffprobe.exe','jellyfin-web\index.html') {
    if (!(Test-Path -LiteralPath (Join-Path $server $file) -PathType Leaf)) {
        throw "Missing $server\$file. Check the portable ZIP layout in README.md."
    }
}
if (Test-Path -LiteralPath "$root\data") {
    throw 'Home Media data already exists. To rebuild just the launcher, run .\Build-Desktop.ps1.'
}
if (Get-NetTCPConnection -State Listen -LocalPort 8096 -ErrorAction SilentlyContinue) {
    throw 'Port 8096 is already in use. Check for an existing Jellyfin server first.'
}

# Keep the setup wizard accessible only on this PC until an admin password is set.
$network = @'
<NetworkConfiguration>
  <AutoDiscovery>false</AutoDiscovery>
  <EnableUPnP>false</EnableUPnP>
  <EnableRemoteAccess>false</EnableRemoteAccess>
  <EnableIPv6>false</EnableIPv6>
  <LocalNetworkAddresses><string>127.0.0.1</string></LocalNetworkAddresses>
</NetworkConfiguration>
'@
& "$PSScriptRoot\Initialize-Library.ps1"
$config = New-Item -ItemType Directory -Path "$root\data\config"
$network | Out-File -LiteralPath (Join-Path $config.FullName 'network.xml') -Encoding utf8 -NoClobber
& "$PSScriptRoot\Build-Desktop.ps1"
Write-Host 'Open Jellyfin on the desktop. When ready, click Open Jellyfin to finish setup.'
