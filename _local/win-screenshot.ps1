# Screenshot the running SDP game window (the Runner.exe process spawned
# by _local/run-windows.ps1). Waits for a stable, non-zero window rect first
# (the game resizes its window at boot), brings it to the foreground, and saves
# a PNG. Used to verify Windows rendering without the IDE - the game window can't
# be driven programmatically, but it can be captured.
#
# Usage:
#   powershell -ExecutionPolicy Bypass -File _local/win-screenshot.ps1 -OutPath shot.png
#   ... -Title "SDP Game"   # window-title filter (default) - other GameMaker games on this
#                           # machine also run as Runner.exe, so never match by process name alone
#   ... -Pid 12345          # capture that Runner process instead (wins over -Title) - use it when
#                           # several SDP builds are open at once (parallel worktrees)
param([string]$OutPath = "win-shot.png", [string]$Title = "SDP Game", [Alias("Pid")][int]$ProcessId = 0)

$ErrorActionPreference = "Stop"
Add-Type -AssemblyName System.Drawing
Add-Type @"
using System;
using System.Runtime.InteropServices;
public class WCap {
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool ShowWindow(IntPtr h, int c);
  public struct RECT { public int Left, Top, Right, Bottom; }
}
"@
$h = [IntPtr]::Zero; $r = New-Object WCap+RECT; $w = 0; $ht = 0; $stable = 0
for ($i = 0; $i -lt 90; $i++) {
  if ($ProcessId) { $p = Get-Process -Id $ProcessId -ErrorAction SilentlyContinue | Where-Object { $_.MainWindowHandle -ne 0 } }
  else {
    $p = Get-Process -Name "Runner" -ErrorAction SilentlyContinue |
         Where-Object { $_.MainWindowHandle -ne 0 -and $_.MainWindowTitle -like "*$Title*" } | Select-Object -First 1
  }
  if ($p) {
    $h = $p.MainWindowHandle
    [WCap]::GetWindowRect($h, [ref]$r) | Out-Null
    $nw = $r.Right - $r.Left; $nh = $r.Bottom - $r.Top
    if ($nw -gt 200 -and $nh -gt 200 -and $nw -eq $w -and $nh -eq $ht) { $stable++ } else { $stable = 0 }
    $w = $nw; $ht = $nh
    if ($stable -ge 3) { break }   # rect unchanged ~1.5s
  }
  Start-Sleep -Milliseconds 500
}
if ($h -eq [IntPtr]::Zero -or $w -le 200) { Write-Error "Runner window not ready (w=$w h=$ht)"; exit 1 }
[WCap]::ShowWindow($h, 9) | Out-Null       # restore if minimised
[WCap]::SetForegroundWindow($h) | Out-Null
Start-Sleep -Seconds 1
[WCap]::GetWindowRect($h, [ref]$r) | Out-Null
$w = $r.Right - $r.Left; $ht = $r.Bottom - $r.Top
$bmp = New-Object System.Drawing.Bitmap($w, $ht)
$g = [System.Drawing.Graphics]::FromImage($bmp)
$g.CopyFromScreen($r.Left, $r.Top, 0, 0, $bmp.Size)
# resolve to a full path so Save doesn't write relative to the DriverStore/cwd
if ([System.IO.Path]::IsPathRooted($OutPath)) { $full = $OutPath }
else { $full = Join-Path (Get-Location).Path $OutPath }
$bmp.Save($full, [System.Drawing.Imaging.ImageFormat]::Png)
$g.Dispose(); $bmp.Dispose()
Write-Host "saved $full ($w x $ht)"
