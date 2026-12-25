# Home Media setup guide

Stream movies, TV shows and documentaries from a Windows PC to a living room TV with [Jellyfin](https://jellyfin.org/). Start the desktop app, pick a show with the TV remote and put the PC to sleep when you're done.

This project adds a small Windows launcher and setup scripts to Jellyfin. It runs on demand, uses your home network and leaves Windows power settings alone. There is no subscription, phone or always-on server requirement. You supply your own videos.

**First time here?** Follow steps 1–5 once. If someone sent you this link, you will be setting up your own server on your own network. You won't need their account or address.

## What you need

- A 64-bit Windows 11 PC with Windows PowerShell 5.1 and space for your videos. Keep it awake during playback.
- An LG TV with Jellyfin available in Apps, or [another Jellyfin client](https://jellyfin.org/downloads/clients/).
- A trusted home network shared by both devices. Either Wi-Fi or Ethernet works. Avoid the guest network.
- A short video for testing. An MP4 with H.264 video and AAC audio is a good first choice.
- Administrator access for the Windows Firewall step only.

This guide is for a **fresh portable installation**. If you already run Jellyfin, back up your server first. Keep your existing server and port settings separate from this walkthrough.

## 1. Download and build the desktop app

1. On GitHub, click **Code → Download ZIP**. Extract the ZIP into a permanent folder such as Documents. Keep the scripts together.
2. In the [official Jellyfin downloads](https://repo.jellyfin.org/?path=/server/windows/latest-stable/amd64), choose the stable Windows **amd64 ZIP**. This works for Intel and AMD x64 PCs. The Windows installer uses a different layout. Check the ZIP's SHA-256 against the one on the official download page.
3. Press **Windows + R**, enter `%LOCALAPPDATA%` and press Enter. Create a folder named `HomeMedia` and a folder named `server` inside it. Extract the **contents** of the ZIP's inner `jellyfin` folder into `server`. Check that the files sit directly here:

```text
%LOCALAPPDATA%\HomeMedia\server\
    jellyfin.exe
    ffmpeg.exe
    ffprobe.exe
    jellyfin-web\
        index.html
    ...other files from the ZIP
```

4. Open the extracted **project** folder containing `Prepare-Desktop.ps1` in File Explorer. Click the address bar, type `powershell` and press Enter. Run this as your normal Windows user:

```powershell
.\Prepare-Desktop.ps1
```

You should see three media folder paths and a **Jellyfin** shortcut on your desktop. The script creates a PC-only network configuration for first use and compiles the C# launcher with the Windows .NET Framework compiler. It stops if a data folder already exists.

> **If Windows blocks a downloaded script:** Review the source first. For a project ZIP you trust, right-click it, choose **Properties → Unblock** if available, then extract it again. Keep your system-wide execution policy in place.

## 2. Set up Jellyfin on the PC

Double-click **Jellyfin** on the desktop. Wait for **Jellyfin is running**, then choose **Open Jellyfin**. The [setup wizard](https://jellyfin.org/docs/general/post-install/setup-wizard/) opens at [http://127.0.0.1:8096](http://127.0.0.1:8096).

1. Name your server **Home Media** and create an administrator account with a unique password. Save it in a password manager.
2. Add three media libraries. Use the full folder paths printed in step 1. **Media folders** in the launcher opens the same location.

| Library name | Content type | Folder under your Windows user folder |
| --- | --- | --- |
| Movies | Movies | `HomeMedia\Movies` |
| TV Shows | Shows | `HomeMedia\TV Shows` |
| Documentaries | Movies | `HomeMedia\Documentaries` |

3. Keep remote access and automatic port mapping off. Finish the wizard and sign in as the administrator.
4. Open **Dashboard → Users**. Create a separate **LivingRoom** user for the TV. Grant playback for the three libraries. Leave administration, deletion and remote access off. A password is recommended. Keep the administrator account for settings.
5. Copy a video into Movies, then use **Dashboard → Libraries → Scan All Libraries**. Play it on the PC before continuing.

<details>
<summary>Optional password-free family profile</summary>

Only on a trusted network with access restricted to the TV, you can leave the LivingRoom password blank and make the profile visible on the login screen. Anyone who can reach the server from an allowed device can then watch the library and share its playback history. Keep a password on the administrator account.

The optional `Pair-TV.ps1` helper expects this exact password-free LivingRoom profile with remote access disabled. Select **Quick Connect** on your TV, then run `.\Pair-TV.ps1` on the PC and enter the code shown on your own TV. You can always use the TV's normal sign-in screen instead.

</details>

## 3. Allow the TV through Windows Firewall

Find the **PC and TV IPv4 addresses** in your router's list of connected devices. Reserve each current address in the router so it stays the same after restarts. Select the PC's active adapter. Ethernet and Wi-Fi have different hardware addresses.

The example below uses **invented addresses**. Replace both with your own. The PC address belongs after `-PC` and the TV address after `-TV`.

1. Open **Windows PowerShell** as administrator using the same Windows account. Run `Set-Location -LiteralPath 'C:\path\to\home-media-main'` with the actual extracted project folder path.
2. Preview the change. Check the printed TV, PC and adapter before continuing.

```powershell
.\Allow-TV.ps1 -PC 192.168.1.10 -TV 192.168.1.20 -CheckOnly
```

3. Apply the same command without `-CheckOnly`:

```powershell
.\Allow-TV.ps1 -PC 192.168.1.10 -TV 192.168.1.20
```

The helper adds one inbound TCP rule for Jellyfin, limited to the TV address, PC address, adapter, network profile and port 8096. It adds no UDP exception. Manual server entry works with discovery off. Leave router port forwarding off.

**Existing rules found?** The helper stops before making changes. Open `wf.msc` and review **Inbound Rules** for this exact copy of `jellyfin.exe`. A broad Allow can defeat the intended restriction and a Block can prevent playback. Record the old settings before disabling any conflicting Jellyfin exceptions for this installation. Leave unrelated programs alone. Retry the preview. If you see a Windows prompt for broader access, check the rules again.

## 4. Tell Jellyfin where to listen

On the PC, open **Dashboard → Networking**. Use your own addresses again. With the example addresses above the fields would look like this:

| Setting | Example |
| --- | --- |
| Bind to local network address | `127.0.0.1, 192.168.1.10` |
| LAN networks | `127.0.0.0/8, 192.168.1.10/32, 192.168.1.20/32` |
| Automatic discovery, remote access and automatic port mapping if shown | Off |

Keep `127.0.0.1` for the PC's own web interface. The `/32` entries each designate a single device address. Save the settings, shut down the server through the Jellyfin dashboard and relaunch it with the desktop shortcut. If the launcher is still open, click **Start Jellyfin** once the server stops.

## 5. Watch on the TV

1. On the LG remote, press **Home → Apps**. Search for **Jellyfin**, install it and open it.
2. Choose **Add Server**. Enter the **PC** address with the port, for example `http://192.168.1.10:8096`. Using `127.0.0.1` here would point back to the TV.
3. Sign in as **LivingRoom** and choose **Remember Me** if offered. Open Movies and test picture, sound, pause, seeking and subtitles.

For everyday use, double-click **Jellyfin** on the PC and open Jellyfin on the TV. Minimize the launcher to keep its taskbar icon. Closing the launcher leaves the server running. Use the administrator dashboard to stop the server cleanly.

## Adding videos and subtitles

Open **Media folders** on the PC. Put completed files into the matching library. Give an external English subtitle file the same base name as the movie, followed by `.en.srt`.

```text
HomeMedia\
    Movies\
        Movie Title (2020)\
            Movie Title (2020).mkv
            Movie Title (2020).en.srt
    TV Shows\
        Series Title (2021)\
            Season 01\
                Series Title (2021) S01E01.mp4
    Documentaries\
        Documentary Title (2022)\
            Documentary Title (2022).mp4
```

If a title is missing, scan the libraries again. For more detail, see Jellyfin's [movie naming guide](https://jellyfin.org/docs/general/server/media/movies/) and [TV naming guide](https://jellyfin.org/docs/general/server/media/shows/).

## Quick fixes

| Symptom | What to check |
| --- | --- |
| Desktop app won't start | Confirm the ZIP layout. If only the shortcut is missing, close the launcher and run `.\Build-Desktop.ps1`. |
| PC works but the TV cannot connect | Run `.\Test-HomeMedia.ps1`. Confirm a TV server address is listed. Check steps 3 and 4 and confirm the TV is on the same network. |
| Switched to Ethernet or changed routers | Reserve the new address, update the server binding and LAN networks, then replace only the helper's old rule using the rollback command below and repeat step 3. Update the TV's server address. |
| Movie freezes or buffers | Test with a short MP4 first. Check Wi-Fi signal and the playback information in Dashboard. Enable [hardware acceleration](https://jellyfin.org/docs/general/administration/hardware-acceleration/) only for hardware you have. |
| PC went to sleep | Wake it and check Jellyfin. These scripts leave sleep settings unchanged. |

### Rollback and maintenance

To remove **only** the new rule created by `Allow-TV.ps1`, use an administrator PowerShell window:

```powershell
Remove-NetFirewallRule -Name 'HomeMedia-TV-8096' -PolicyStore PersistentStore -Confirm
```

Keep Jellyfin updated. Shut the server down before replacing the portable server files or backing up `%LOCALAPPDATA%\HomeMedia\data`. Back up the videos separately. Git tracks source and documentation. Keep media, credentials, real network settings and server data outside this checkout.

### What's in this project?

| File | Purpose |
| --- | --- |
| `HomeMedia.cs` and `Build-Desktop.ps1` | Windows Forms app and local build script |
| `Prepare-Desktop.ps1` and `Initialize-Library.ps1` | First-run setup and empty media folders |
| `Allow-TV.ps1` | Scoped Windows Firewall exception for a new installation |
| `Start-HomeMedia.ps1` and `Test-HomeMedia.ps1` | Optional console launch and local diagnostics |
| `Pair-TV.ps1` | Optional pairing for a password-free LivingRoom viewer |
| `Show-Login.ps1` | Legacy helper for an existing local Windows-protected Admin.xml. Fresh installs do not need it. |

Home Media is an independent launcher for [Jellyfin](https://jellyfin.org/). Jellyfin and your media are obtained separately.
