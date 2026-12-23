[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$base = Join-Path $env:LOCALAPPDATA 'HomeMedia'
$server = Invoke-RestMethod -Uri 'http://127.0.0.1:8096/System/Info/Public' -TimeoutSec 8
if (!$server.StartupWizardCompleted) { throw 'Finish initial setup on the desktop.' }
Write-Output "Server $($server.ServerName) / Jellyfin $($server.Version)"
$listeners = Get-NetTCPConnection -State Listen -LocalPort 8096
foreach ($listener in $listeners) {
    $address = $listener.LocalAddress
    if ((Get-Process -Id $listener.OwningProcess).Path -ne "$base\server\jellyfin.exe") {
        throw 'Unexpected service on TCP 8096.'
    }
    if ($address -ne '127.0.0.1') { Write-Output "TV server address http://${address}:8096" }
}
foreach ($folder in 'Movies','TV Shows','Documentaries') {
    if (!(Test-Path -LiteralPath "$HOME\HomeMedia\$folder" -PathType Container)) {
        throw "Missing library folder $folder"
    }
}
Write-Output 'All three library folders are present. Test playback on the TV separately.'
Get-NetFirewallApplicationFilter -Program "$base\server\jellyfin.exe" -ErrorAction SilentlyContinue |
    Get-NetFirewallRule | Where-Object Direction -eq Inbound |
    Format-Table DisplayName,Enabled,Action,Profile
