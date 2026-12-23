# Home Media

An on-demand Jellyfin server for a Windows desktop and an LG webOS TV on the same home network. The PC must stay awake during playback. No phone, background service, scheduled task, or power-plan adjustment is required.

## Watching

1. Double-click **Jellyfin** on the desktop. The Home Media window starts the server if needed. Minimize it to keep the taskbar icon visible. To keep the icon after exiting, right-click the running app on the taskbar and choose **Pin to taskbar**.
2. Open Jellyfin on the TV. On first use, enter the address shown by **Check server**. Choose Quick Connect, then run **3 Pair TV** on the PC and enter the code shown on your own TV. The TV uses a non-admin account called LivingRoom.
3. Use the remote to browse, play, pause and resume. After watching, put the PC to sleep as usual. Closing the app window leaves the server running. Use the Jellyfin admin dashboard for a clean server shutdown.

## Desktop app

Run `./Build-Desktop.ps1` from Windows PowerShell after installing the portable server. It builds HomeMedia.cs with the Windows .NET Framework compiler and uses the installed Jellyfin icon. The app and shortcuts stay local. **Open Jellyfin** opens the web interface and **Media folders** opens the library in Explorer. The status reflects the local server health check, not network access from the TV.

The first connection also requires a local Windows Firewall exception. On the configured PC, review the local script in %LOCALAPPDATA%\HomeMedia\Allow-LG.ps1. The desktop shortcut **2 Allow LG TV** runs it. Right-click and choose **Run as administrator**. Confirm the displayed addresses before typing YES. **Undo TV access** reverses the rule the same way. Do not open a router port.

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
- Pair-TV.ps1 uses a Windows-protected LivingRoom.xml credential in %LOCALAPPDATA%\HomeMedia, available to the same Windows account on this PC. **Show local login** reveals the saved initial credentials. Store them in a password manager. If the viewer password changes, refresh its saved login under the original Windows account with the command below. Repeat with Admin and Admin.xml if that password changes.

```powershell
Get-Credential -UserName LivingRoom -Message 'Enter the current Jellyfin password' |
    Export-Clixml -LiteralPath "$env:LOCALAPPDATA\HomeMedia\LivingRoom.xml"
```

## If the TV cannot connect

Open http://127.0.0.1:8096 on the desktop. If that works, check the TV and PC are on the same non-guest network. Use the PC address on the TV. The installed rule and server binding are specific to the current Wi-Fi adapter and addresses. After an address change or a move to Ethernet, recheck those settings before pairing. The firewall shortcut is specific to the original Windows rule. Keep automatic router port mapping off.
