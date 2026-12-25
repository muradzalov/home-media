# Add one inbound rule for a fresh installation. Leave existing exceptions alone.
[CmdletBinding(SupportsShouldProcess)]
param(
    [Parameter(Mandatory)][ipaddress]$PC,
    [Parameter(Mandatory)][ipaddress]$TV,
    [switch]$CheckOnly
)
$ErrorActionPreference = 'Stop'
foreach ($ip in $PC,$TV) {
    if ($ip.AddressFamily -ne 'InterNetwork' -or
        $ip.IPAddressToString -notmatch '^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)') {
        throw 'Use private IPv4 addresses from your home router.'
    }
}
if ($PC.Equals($TV)) { throw 'The desktop and TV need different addresses.' }
$exe = Join-Path $env:LOCALAPPDATA 'HomeMedia\server\jellyfin.exe'
if (!(Test-Path -LiteralPath $exe -PathType Leaf)) { throw "Missing $exe" }
$local = @(Get-NetIPAddress -AddressFamily IPv4 -IPAddress $PC.IPAddressToString -AddressState Preferred)
if ($local.Count -ne 1) { throw 'Check the IP address of your active home adapter.' }
$adapter = $local[0]
$profile = (Get-NetConnectionProfile -InterfaceIndex $adapter.InterfaceIndex).NetworkCategory.ToString()
if ($profile -notin 'Private','Public') { throw 'Use an unmanaged home network.' }
$policy = Get-NetFirewallProfile -Name $profile -PolicyStore ActiveStore
if ($policy.Enabled -ne 'True' -or $policy.DefaultInboundAction -ne 'Block') {
    throw 'Check Windows Firewall. The active profile must block unmatched inbound connections.'
}
$name = 'HomeMedia-TV-8096'
$existing = Get-NetFirewallRule -PolicyStore ActiveStore -Direction Inbound -Enabled True |
    Where-Object { $_.Name -eq $name -or ($_ | Get-NetFirewallApplicationFilter).Program -eq $exe }
if ($existing) {
    $existing | Format-Table Name,DisplayName,Profile,Action
    throw 'Existing Jellyfin rules found. Review them first. No rules changed.'
}
$rule = @{
    Name = $name
    DisplayName = 'Home Media - TV only'
    Program = $exe
    Profile = $profile
    Direction = 'Inbound'
    Action = 'Allow'
    Protocol = 'TCP'
    LocalPort = 8096
    LocalAddress = $PC.IPAddressToString
    RemoteAddress = $TV.IPAddressToString
    InterfaceAlias = $adapter.InterfaceAlias
    EdgeTraversalPolicy = 'Block'
}
Write-Host "TV $TV to $PC on TCP 8096 via $($adapter.InterfaceAlias) ($profile)"
if ($CheckOnly) { Write-Host 'Preview only. No rules changed.'; return }
if ($PSCmdlet.ShouldProcess($exe,'Allow this TV to connect to Jellyfin')) {
    New-NetFirewallRule @rule -PolicyStore PersistentStore | Out-Null
    Get-NetFirewallRule -Name $name -PolicyStore ActiveStore |
        Get-NetFirewallAddressFilter | Format-Table LocalAddress,RemoteAddress
}
