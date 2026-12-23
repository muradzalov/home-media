$ErrorActionPreference='Stop'
Add-Type -AssemblyName System.Windows.Forms
$choice=[System.Windows.Forms.MessageBox]::Show('LivingRoom has no password. Show the administrator password for server settings? Only do this in private.','Home Media','YesNo','Question','Button2')
if ($choice -ne 'Yes') {return}
$c=Import-Clixml -LiteralPath (Join-Path $PSScriptRoot 'Admin.xml')
[System.Windows.Forms.MessageBox]::Show(($c.UserName + [Environment]::NewLine + $c.GetNetworkCredential().Password),'Home Media - close after use') | Out-Null
