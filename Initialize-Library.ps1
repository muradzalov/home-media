# Creates empty folders only. Existing files and extra libraries stay intact.
[CmdletBinding()]
param([string]$Root = (Join-Path $HOME 'HomeMedia'))

$ErrorActionPreference = 'Stop'
foreach ($library in 'Movies', 'TV Shows', 'Documentaries') {
    $path = Join-Path $Root $library
    [System.IO.Directory]::CreateDirectory($path).FullName
}
