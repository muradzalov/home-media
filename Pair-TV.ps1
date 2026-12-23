# Alternate sign-in for the local, password-free viewer.
[CmdletBinding()]
param([string]$Code)
$ErrorActionPreference = 'Stop'
$base = Join-Path $env:LOCALAPPDATA 'HomeMedia'
$listener = Get-NetTCPConnection -LocalAddress 127.0.0.1 -LocalPort 8096 -State Listen
if ((Get-Process -Id $listener.OwningProcess).Path -ne "$base\server\jellyfin.exe") {
    throw 'Start Home Media before pairing.'
}
if (!$Code) {
    Write-Host 'Open Jellyfin on the LG TV and choose Quick Connect.'
    $Code = Read-Host 'Enter only the code currently on your TV'
}
$Code = $Code -replace '\s',''
if ($Code -notmatch '^[0-9]{6}$') { throw 'Expected a six-digit TV code.' }
$request = @{
    Headers = @{Authorization='MediaBrowser Client="HomeMedia", Device="Desktop", DeviceId="HomeMedia-Pair", Version="1.0"'}
    Method = 'Post'
    TimeoutSec = 10
    MaximumRedirection = 0
}
$url = 'http://127.0.0.1:8096'
$body = @{Username='LivingRoom'; Pw=''} | ConvertTo-Json -Compress
$login = Invoke-RestMethod @request -Uri "$url/Users/AuthenticateByName" -ContentType 'application/json' -Body $body
if (!$login.AccessToken) { throw 'Unable to sign in.' }
$request.Headers.Authorization += ', Token="' + $login.AccessToken + '"'
try {
    if ($login.User.Policy.IsAdministrator -ne $false -or $login.User.Policy.EnableRemoteAccess -ne $false) {
        throw 'Pairing requires a local viewer without administrator privileges.'
    }
    $ok = Invoke-RestMethod @request -Uri "$url/QuickConnect/Authorize?code=$Code"
    if ($ok -ne $true) { throw 'The code expired. Try again with a fresh code.' }
    Write-Output 'Paired as LivingRoom. Return to the TV.'
} finally {
    Invoke-RestMethod @request -Uri "$url/Sessions/Logout" | Out-Null
}
