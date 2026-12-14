# The autotest's helper on Windows: another program with a window of its own, that also presses real keys. Runs in the desktop session
# beside the game. The game writes "<n> <command> end" into gmdesktopinput_autotest_req.txt in its save folder, this answers
# "<n> ok ... end" in gmdesktopinput_autotest_res.txt. It clicks and types only in the game's window and in its own.
# Usage: gdi_helper.ps1 [-Save <folder>] [-Log <file>] [-Minutes 10]
param([string]$Save = (Join-Path $env:LOCALAPPDATA 'GMDesktopInput'), [string]$Log = '', [double]$Minutes = 10)
$ErrorActionPreference = 'Continue'
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class GdiHelp
{
    [DllImport("user32.dll")] public static extern bool SetProcessDpiAwarenessContext(IntPtr v);
    [DllImport("user32.dll")] public static extern bool SetCursorPos(int x, int y);
    [DllImport("user32.dll")] public static extern bool GetCursorPos(out POINT p);
    [DllImport("user32.dll")] public static extern void mouse_event(uint f, int dx, int dy, uint d, UIntPtr e);
    [DllImport("user32.dll")] public static extern void keybd_event(byte vk, byte scan, uint f, UIntPtr e);
    [DllImport("user32.dll")] public static extern short GetKeyState(int vk);
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] static extern int GetWindowTextW(IntPtr h, System.Text.StringBuilder s, int n);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)] public static extern IntPtr FindWindowW(string c, string t);
    [DllImport("user32.dll")] public static extern bool PostMessageW(IntPtr h, uint m, IntPtr w, IntPtr l);
    [DllImport("user32.dll")] static extern IntPtr WindowFromPoint(POINT p);
    [DllImport("user32.dll")] static extern IntPtr GetAncestor(IntPtr h, uint f);
    // somebody may be using this computer: click and type only where the game or this helper is
    public static IntPtr Game() { return FindWindowW("YYGameMakerYY", "GMDesktopInput"); }
    public static bool Ours(IntPtr h, IntPtr own) { return h != IntPtr.Zero && (h == own || h == Game()); }
    public static bool OursAt(int x, int y, IntPtr own) { POINT p; p.x = x; p.y = y; return Ours(GetAncestor(WindowFromPoint(p), 2), own); }
    public static string Front()
    {
        IntPtr h = GetForegroundWindow();
        var s = new System.Text.StringBuilder(99);
        GetWindowTextW(h, s, 99);
        return h + " \"" + s + "\"";
    }
    [DllImport("dwmapi.dll")] static extern int DwmGetWindowAttribute(IntPtr h, int a, out RECT r, int n);
    [StructLayout(LayoutKind.Sequential)] public struct RECT { public int left, top, right, bottom; }
    [StructLayout(LayoutKind.Sequential)] public struct POINT { public int x, y; }
    // what a person sees of a window, without the invisible borders
    public static string Frame(IntPtr h)
    {
        RECT r;
        DwmGetWindowAttribute(h, 9, out r, 16);
        return r.left + " " + r.top + " " + (r.right - r.left) + " " + (r.bottom - r.top);
    }
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)] static extern IntPtr CreateFileW(string n, uint a, uint s, IntPtr p, uint d, uint f, IntPtr t);
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode)] static extern bool DefineDosDeviceW(uint f, string n, string t);
    [DllImport("kernel32.dll")] static extern bool DeviceIoControl(IntPtr h, uint c, IntPtr i, int il, byte[] o, int ol, out int n, IntPtr v);
    [DllImport("kernel32.dll")] static extern bool CloseHandle(IntPtr h);
    // the lamps the driver says are lit: caps num scroll; "" when it doesn't say
    public static string Lamps()
    {
        string name = "gdi_help_kbd";
        if (!DefineDosDeviceW(1, name, "\\Device\\KeyboardClass0")) return "";
        IntPtr h = CreateFileW("\\\\.\\" + name, 0, 3, IntPtr.Zero, 3, 0, IntPtr.Zero);
        DefineDosDeviceW(2, name, null);
        if (h == new IntPtr(-1)) return "";
        byte[] o = new byte[4];
        int n;
        bool ok = DeviceIoControl(h, 0x000B0040, IntPtr.Zero, 0, o, 4, out n, IntPtr.Zero);
        CloseHandle(h);
        return ok ? ((o[2] >> 2) & 1) + " " + ((o[2] >> 1) & 1) + " " + (o[2] & 1) : "";
    }
}
'@
[GdiHelp]::SetProcessDpiAwarenessContext([IntPtr](-4)) | Out-Null   # desktop pixels, like the extension
function Write-Log([string]$t) { if ($Log -ne '') { Add-Content -Path $Log -Value ("{0:HH:mm:ss.fff} {1}" -f (Get-Date), $t) } }
New-Item -ItemType Directory -Force $Save | Out-Null
$req = Join-Path $Save 'gmdesktopinput_autotest_req.txt'; $res = Join-Path $Save 'gmdesktopinput_autotest_res.txt'
$script:got = 0
$form = New-Object System.Windows.Forms.Form
$form.FormBorderStyle = 'None'; $form.StartPosition = 'Manual'; $form.Text = 'GMDesktopInput helper'
$form.BackColor = [System.Drawing.Color]::Orange; $form.KeyPreview = $true
$form.Add_KeyDown({ $script:got++ })
$form.Add_FormClosing({ param($s, $e) if (-not $script:quit) { $e.Cancel = $true } })
$here = New-Object 'GdiHelp+POINT'; [GdiHelp]::GetCursorPos([ref]$here) | Out-Null

function Wait-Pump([int]$ms) { $t = [Diagnostics.Stopwatch]::StartNew(); while ($t.ElapsedMilliseconds -lt $ms) { [System.Windows.Forms.Application]::DoEvents(); Start-Sleep -Milliseconds 5 } }
function Press([int]$vk, [bool]$up)
{
    if (-not $up -and -not [GdiHelp]::Ours([GdiHelp]::GetForegroundWindow(), $form.Handle)) { return }
    [GdiHelp]::keybd_event($vk, 0, $(if ($up) { 2 } else { 0 }), [UIntPtr]::Zero)
}
function Click-At([int]$x, [int]$y)
{
    if (-not [GdiHelp]::OursAt($x, $y, $form.Handle)) { return 'no another-window-covers-the-game' }
    [GdiHelp]::SetCursorPos($x, $y) | Out-Null; Wait-Pump 60
    [GdiHelp]::mouse_event(2, 0, 0, 0, [UIntPtr]::Zero); Wait-Pump 60; [GdiHelp]::mouse_event(4, 0, 0, 0, [UIntPtr]::Zero); Wait-Pump 250
    return 'ok'
}
function Show-At($p, [string]$style)
{
    if (-not $form.Visible) { $form.Show() }
    if ($form.WindowState -ne 'Normal') { $form.WindowState = 'Normal' }
    $form.FormBorderStyle = $style
    $form.Bounds = New-Object System.Drawing.Rectangle ([int]$p[1]), ([int]$p[2]), ([int]$p[3]), ([int]$p[4])
    $form.TopMost = $true; $form.BringToFront()
    Wait-Pump 250
    return "ok $([GdiHelp]::Frame($form.Handle))"
}
function Run-Command($p)
{
    switch ($p[0])
    {
        'ping' { return 'ok' }
        'window' { return Show-At $p 'None' }
        'frame' { return Show-At $p 'Sizable' }
        'minimize' { $form.WindowState = 'Minimized'; Wait-Pump 400; return 'ok' }
        'close' { $form.Hide(); Wait-Pump 100; return 'ok' }
        'click' { return Click-At ([int]$p[1]) ([int]$p[2]) }
        'focus' { $form.Activate(); return Click-At ($form.Left + 100) ($form.Top + 100) }
        # F8 and F9 in turn: they mean nothing in the game and in this window
        'keys'
        {
            if (-not [GdiHelp]::Ours([GdiHelp]::GetForegroundWindow(), $form.Handle)) { return 'no another-window-is-in-front' }
            $script:got = 0
            for ($i = 0; $i -lt [int]$p[1]; $i++) { $vk = 0x77 + ($i % 2); Press $vk $false; Wait-Pump 20; Press $vk $true; Wait-Pump ([int]$p[2] - 20) }
            return "ok $script:got"
        }
        'hold' { for ($t = 0; $t -lt [int]$p[1]; $t += 40) { Press 0x77 $false; Wait-Pump 40 }; Press 0x77 $true; return 'ok' }   # what a held key sends
        'modifiers' { foreach ($vk in 0x10, 0x11, 0xA1) { Press $vk $false; Wait-Pump 40; Press $vk $true; Wait-Pump 40 }; Press 0x12 $false; Press 0x10 $false; Wait-Pump 40; Press 0x10 $true; Press 0x12 $true; return 'ok' }
        'lamps'
        {
            [System.Windows.Forms.Application]::DoEvents()
            $l = [GdiHelp]::Lamps()
            if ($l -eq '') { return 'no' }
            return "ok $l $([int][Console]::CapsLock) $([int][Console]::NumberLock) $([GdiHelp]::GetKeyState(0x91) -band 1)"
        }
        'quit' { $script:quit = $true; return 'ok' }
        default { return 'no' }
    }
}
$script:quit = $false; $last = ''
$deadline = (Get-Date).AddMinutes($Minutes)
while (-not $script:quit -and (Get-Date) -lt $deadline)
{
    Wait-Pump 20
    if (-not (Test-Path $req)) { continue }
    $line = ''
    try { $line = [IO.File]::ReadAllText($req).Trim() } catch { continue }
    $p = @($line -split '\s+')
    if ($p.Count -lt 3 -or $p[-1] -ne 'end' -or $p[0] -eq $last) { continue }
    $last = $p[0]
    $a = Run-Command @($p[1..($p.Count - 2)])
    Write-Log "$line -> $a   (in front: $([GdiHelp]::Front()))"
    [IO.File]::WriteAllText("$res.tmp", "$last $a end")
    Move-Item -Force "$res.tmp" $res
}
$form.Dispose()
[GdiHelp]::SetCursorPos($here.x, $here.y) | Out-Null
