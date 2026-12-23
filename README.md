# Home Media

An on-demand Jellyfin server for a Windows desktop and an LG webOS TV on the same home network. The PC must stay awake during playback. No phone, background service, scheduled task, or power-plan adjustment is required.

## Watching

1. Double-click **Jellyfin** on the desktop. The Home Media window starts the server if needed. Minimize it to keep the taskbar icon visible. To keep the icon after exiting, right-click the running app on the taskbar and choose **Pin to taskbar**.
2. Open Jellyfin on the TV. The paired TV should remember **LivingRoom**. If a sign-in screen appears on either device, select **LivingRoom**, leave the password blank, keep **Remember Me** checked and choose **Sign In** if needed. On a new TV, first enter the address shown by **Check server**. **3 Pair TV** is an optional fallback for Quick Connect.
3. Use the remote to browse, play, pause and resume. After watching, put the PC to sleep as usual. Closing the app window leaves the server running. Use the Jellyfin admin dashboard for a clean server shutdown.

## Desktop app

Run `./Build-Desktop.ps1` from Windows PowerShell after installing the portable server. It builds HomeMedia.cs with the Windows .NET Framework compiler and uses the installed Jellyfin icon. The app and shortcuts stay local. **Open Jellyfin** opens the web interface and **Media folders** opens the library in Explorer. The status reflects the local server health check, not network access from the TV.

The first connection also requires a local Windows Firewall exception. On the configured PC, review the local script in %LOCALAPPDATA%\HomeMedia\Allow-LG.ps1. The desktop shortcut **2 Allow LG TV** runs it. Right-click and choose **Run as administrator**. Confirm the displayed addresses before typing YES. **Undo TV access** blocks that TCP rule. Other rules, including UDP, remain unchanged. Check for broader exceptions separately. Do not open a router port.

## Local helper backups

Keep machine-specific copies in %LOCALAPPDATA%\HomeMedia, outside this checkout.

- **Show-Login.ps1** is the viewer for the administrator credential. Copy it beside the locally created Admin.xml to restore the helper. Never put Admin.xml in the repo. The protected file depends on the original Windows account and computer. Keep a separate recovery copy of the password in a password manager.
- **Allow-LG.ps1.example** is a template for an existing Jellyfin inbound TCP rule on the Public Wi-Fi profile. Copy it outside the repo as Allow-LG.ps1. Replace the four placeholders for the local firewall rule name, PC IPv4 address, TV IPv4 address and TV MAC address. The rule name is the Windows rule's internal Name, not DisplayName. Review the script and run it with -CheckOnly before applying it. This template does not recreate a missing rule.

## Adding media

The desktop **Library** shortcut opens the media root. Add completed files here and use Scan All Libraries in the Jellyfin dashboard if automatic detection takes time.

| Folder | Type | Example relative path |
| --- | --- | --- |
| Movies | Movies | Movies/Title (2020)/Title (2020).mp4 |
| TV Shows | Shows | TV Shows/Title (2020)/Season 01/Title (2020) S01E01.mkv |
| Documentaries | Movies | Documentaries/Title (2020)/Title (2020).mkv |

Documentaries starts with stand-alone films. The playback sample is [Big Buck Bunny](https://studio.blender.org/projects/big-buck-bunny/), (c) Blender Foundation, [CC BY 3.0](https://creativecommons.org/licenses/by/3.0/). No video files are distributed in this repository.

## Local layout and recovery

This repository versions helper scripts. It does not contain an installer or a backup of the library, credentials, metadata, or viewing history.

- Run Initialize-Library.ps1 to create missing folders under %USERPROFILE%\HomeMedia.
- The [portable Windows x64 Jellyfin release](https://repo.jellyfin.org/?path=/server/windows/stable/) lives in %LOCALAPPDATA%\HomeMedia\server with jellyfin.exe, jellyfin-web and ffmpeg.exe at that level. The initial version was 12.4. Verify the published SHA256 before extracting a release.
- Server configuration and database files live in %LOCALAPPDATA%\HomeMedia\data. Stop Jellyfin before making an offline backup or replacing binaries. Back up media separately. Keep the portable installation updated.
- For a fresh setup, bind only to loopback during initial configuration. Disable remote connections, automatic port mapping and discovery. Create a separate viewer without administration or deletion rights. Add the libraries above, then bind to the desktop's home-network IPv4 address and loopback. Limit LAN subnets to the desktop, loopback and TV. Restrict the inbound Windows rule to this executable, the TV source address, the home interface and TCP 8096.
- This installation uses AMD AMF when transcoding is necessary. Direct Play is preferred. Test-HomeMedia.ps1 reports the server address, folder presence and local firewall status. End-to-end playback still needs a TV.
- LivingRoom is visible and has no password. Anyone who can reach it from a permitted address can view the library and share playback history. Keep external access disabled and the network limited to trusted devices. Pair-TV.ps1 expects this local-only viewer account. If you add a viewer password later, use direct sign-in instead.
- **Show local login** retrieves only the administrator password. The admin account is hidden on the sign-in screen. Use manual login for administration. If you change its password, update the Windows-protected copy from the same Windows account on this PC.

```powershell
Get-Credential -UserName Admin -Message 'Enter the current Jellyfin administrator password' |
    Export-Clixml -LiteralPath "$env:LOCALAPPDATA\HomeMedia\Admin.xml"
```

## If the TV cannot connect

Open http://127.0.0.1:8096 on the desktop. If that works, check the TV and PC are on the same non-guest network. Use the PC address on the TV. The installed rule and server binding are specific to the current Wi-Fi adapter and addresses. After an address change or a move to Ethernet, recheck those settings before pairing. The firewall shortcut is specific to the original Windows rule. Keep automatic router port mapping off.
