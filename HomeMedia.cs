using System;
using System.Diagnostics;
using System.Drawing;
using System.IO;
using System.Linq;
using System.Net;
using System.Net.NetworkInformation;
using System.Runtime.InteropServices;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;
using System.Xml.Linq;

internal sealed class HomeMedia : Form
{
    const string Url = "http://127.0.0.1:8096";
    static readonly string Root = Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.LocalApplicationData), "HomeMedia");
    static readonly string Server = Path.Combine(Root, "server");
    static readonly string Exe = Path.Combine(Server, "jellyfin.exe");
    readonly Label status = new Label();
    readonly Button main = new Button();
    readonly System.Windows.Forms.Timer timer = new System.Windows.Forms.Timer { Interval = 3000 };
    bool busy, online;
    DateTime waitingUntil;

    [DllImport("user32.dll")] static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] static extern bool SetForegroundWindow(IntPtr handle);
    [DllImport("user32.dll")] static extern bool ShowWindow(IntPtr handle, int command);

    [STAThread]
    static void Main()
    {
        bool first;
        using (var single = new Mutex(true, @"Local\HomeMedia.Jellyfin.Desktop", out first))
        {
            if (!first)
            {
                foreach (var p in Process.GetProcessesByName("HomeMedia"))
                    using (p)
                        if (p.MainWindowHandle != IntPtr.Zero && p.MainWindowTitle == "Home Media - Jellyfin")
                        {
                            ShowWindow(p.MainWindowHandle, 9);
                            SetForegroundWindow(p.MainWindowHandle);
                            break;
                        }
                return;
            }
            SetProcessDPIAware();
            Application.EnableVisualStyles();
            Application.Run(new HomeMedia());
        }
    }

    HomeMedia()
    {
        Text = "Home Media - Jellyfin";
        Icon = Icon.ExtractAssociatedIcon(Application.ExecutablePath);
        ShowInTaskbar = true;
        StartPosition = FormStartPosition.CenterScreen;
        FormBorderStyle = FormBorderStyle.FixedSingle;
        MaximizeBox = false;
        BackColor = Color.FromArgb(19, 24, 36);
        ForeColor = Color.White;
        Font = new Font("Segoe UI", 10);
        ClientSize = new Size(452, 219);
        var logo = Path.Combine(Server, @"jellyfin-web\favicons\touchicon144.png");
        if (File.Exists(logo))
            Controls.Add(new PictureBox { Image = Image.FromFile(logo), SizeMode = PictureBoxSizeMode.Zoom, Bounds = new Rectangle(22, 23, 56, 56) });
        Controls.Add(new Label { Text = "Home Media", Font = new Font("Segoe UI", 17, FontStyle.Bold), Bounds = new Rectangle(90, 17, 340, 36) });
        status.Bounds = new Rectangle(92, 56, 342, 32);
        status.Text = "Checking Jellyfin...";
        Controls.Add(status);
        AddButton(main, "Starting...", 26, Color.FromArgb(37, 100, 186));
        main.Enabled = false;
        main.Click += async (s,e) => { if (online) Open(Url); else await RefreshServer(true); };
        var folder = new Button();
        AddButton(folder, "Media folders", 234, Color.FromArgb(48, 59, 80));
        folder.Click += (s,e) => Open(Path.Combine(Environment.GetFolderPath(Environment.SpecialFolder.UserProfile), "HomeMedia"));
        Controls.Add(new Label { Text = "Minimize to keep this icon on your taskbar.\nClosing this window leaves Jellyfin running.", ForeColor = Color.LightSteelBlue, Bounds = new Rectangle(24, 158, 412, 54) });
        AutoScaleDimensions = new SizeF(96,96);
        AutoScaleMode = AutoScaleMode.Dpi;
        Shown += async (s,e) => { await RefreshServer(true); if (!IsDisposed) timer.Start(); };
        timer.Tick += async (s,e) => await RefreshServer(false);
        FormClosed += (s,e) => timer.Dispose();
    }

    void AddButton(Button b, string title, int left, Color color)
    {
        b.Bounds = new Rectangle(left, 95, 192, 44);
        b.FlatStyle = FlatStyle.Flat;
        b.FlatAppearance.BorderSize = 0;
        b.BackColor = color;
        b.Text = title;
        b.Cursor = Cursors.Hand;
        Controls.Add(b);
    }

    void Open(string path)
    {
        try { Process.Start(new ProcessStartInfo(path) { UseShellExecute = true }); }
        catch (Exception ex) { MessageBox.Show(this, ex.Message, Text); }
    }

    static bool Running()
    {
        foreach (var p in Process.GetProcessesByName("jellyfin"))
            using (p)
                if (String.Equals(p.MainModule.FileName, Exe, StringComparison.OrdinalIgnoreCase)) return true;
        return false;
    }

    static void StartServer()
    {
        if (IPGlobalProperties.GetIPGlobalProperties().GetActiveTcpListeners().Any(a => a.Port == 8096))
            throw new InvalidOperationException("Another program is already using port 8096.");
        string data = Path.Combine(Root, "data");
        var config = XElement.Load(Path.Combine(data, @"config\network.xml"));
        if ((bool?)config.Element("EnableRemoteAccess") != false || (bool?)config.Element("EnableUPnP") != false)
            throw new InvalidOperationException("Review Jellyfin's local network settings before starting.");
        string args = String.Format("--datadir \"{0}\" --webdir \"{1}\" --ffmpeg \"{2}\"",
            data, Path.Combine(Server, "jellyfin-web"), Path.Combine(Server, "ffmpeg.exe"));
        using (Process.Start(new ProcessStartInfo(Exe, args) {
            UseShellExecute = false, WorkingDirectory = Server, CreateNoWindow = true
        })) { }
    }

    static bool Healthy()
    {
        var request = (HttpWebRequest)WebRequest.Create(Url + "/health");
        request.Proxy = null;
        request.AllowAutoRedirect = false;
        request.Timeout = request.ReadWriteTimeout = 1500;
        try {
            using (var response = request.GetResponse())
            using (var reader = new StreamReader(response.GetResponseStream()))
                return reader.ReadToEnd().Trim() == "Healthy";
        } catch (WebException ex) { if (ex.Response != null) ex.Response.Dispose(); return false; }
    }

    async Task RefreshServer(bool start)
    {
        if (busy) return;
        busy = true;
        try
        {
            if (start) waitingUntil = DateTime.UtcNow.AddSeconds(45);
            bool running = await Task.Run(() => {
                if (Running()) return true;
                if (!start) return false;
                StartServer();
                return true;
            });
            online = running && await Task.Run((Func<bool>)Healthy);
            if (IsDisposed) return;
            bool waiting = running && !online && DateTime.UtcNow < waitingUntil;
            status.Text = online ? "Jellyfin is running" : waiting ? "Starting Jellyfin..." :
                running ? "Server not responding" : "Jellyfin is stopped";
            status.ForeColor = online ? Color.Aquamarine : Color.Wheat;
            main.Text = online ? "Open Jellyfin" : waiting ? "Starting..." : running ? "Check again" : "Start Jellyfin";
            main.Enabled = !waiting;
        }
        catch (Exception ex)
        {
            if (IsDisposed) return;
            online = false;
            status.Text = "Jellyfin unavailable";
            main.Text = "Try again";
            main.Enabled = true;
            if (start) MessageBox.Show(this, ex.Message, Text);
        }
        finally { busy = false; }
    }
}
