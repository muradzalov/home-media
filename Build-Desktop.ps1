# Build with Windows' .NET Framework compiler. No downloads or admin rights.
$ErrorActionPreference = 'Stop'
$root = Join-Path $env:LOCALAPPDATA 'HomeMedia'
$exe = Join-Path $root 'HomeMedia.exe'
$icon = Get-ChildItem "$root\server\jellyfin-web\favicon*.ico" | Select-Object -First 1
if (!$icon) { throw 'Install the Jellyfin web client first.' }
if (Get-Process HomeMedia -ErrorAction SilentlyContinue | Where-Object Path -eq $exe) {
    throw 'Close the Home Media window before rebuilding.'
}
$compiler = "$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe"
& $compiler /nologo /target:winexe /optimize+ "/win32icon:$($icon.FullName)" "/out:$exe" "$PSScriptRoot\HomeMedia.cs"
if ($LASTEXITCODE) { throw 'Build failed' }
$desktop = [Environment]::GetFolderPath('DesktopDirectory')
$shell = New-Object -ComObject WScript.Shell
$links = @("$desktop\Jellyfin.lnk")
if (Test-Path "$desktop\Home Media\1 Start Jellyfin.lnk") {
    $links += "$desktop\Home Media\1 Start Jellyfin.lnk"
}
foreach ($path in $links) {
    $link = $shell.CreateShortcut($path)
    if ($link.TargetPath -and $link.TargetPath -ne $exe -and
        !($path -like '*\1 Start Jellyfin.lnk' -and $link.Arguments.Contains("$PSScriptRoot\Start-HomeMedia.ps1"))) {
        throw "Unrelated shortcut found at $path"
    }
    $link.TargetPath = $exe
    $link.Arguments = ''
    $link.WorkingDirectory = $root
    $link.IconLocation = "$exe,0"
    $link.Description = 'Start Jellyfin or show the running Home Media server'
    $link.WindowStyle = 1
    $link.Save()
}
