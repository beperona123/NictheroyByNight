param (
    [string]$OutPath = "C:\Users\Beper\.gemini\antigravity-cli\brain\52a0f351-b9bf-42ad-a1b0-0293c4c4b054\scratch\screenshot.png"
)

$sig = @"
using System;
using System.Runtime.InteropServices;

public class Win32 {
    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr OpenDesktop(string lpszDesktop, uint dwFlags, bool fInherit, uint dwDesiredAccess);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SetThreadDesktop(IntPtr hDesktop);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

    [DllImport("user32.dll", SetLastError = true)]
    public static extern bool SetForegroundWindow(IntPtr hWnd);
}
"@

Add-Type -TypeDefinition $sig -PassThru | Out-Null
Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing

# Switch to default interactive desktop
$hDesk = [Win32]::OpenDesktop("default", 0, $false, 0x01FF)
if ($hDesk -ne [IntPtr]::Zero) {
    [Win32]::SetThreadDesktop($hDesk) | Out-Null
}

# Focus Fortnite window
$hwnd = [Win32]::FindWindow($null, "Fortnite  ")
if ($hwnd -ne [IntPtr]::Zero) {
    [Win32]::SetForegroundWindow($hwnd) | Out-Null
    Start-Sleep -Milliseconds 250
}

$bounds = [System.Windows.Forms.Screen]::PrimaryScreen.Bounds
$bmp = New-Object System.Drawing.Bitmap $bounds.Width, $bounds.Height
$graphics = [System.Drawing.Graphics]::FromImage($bmp)
$graphics.CopyFromScreen($bounds.Location, [System.Drawing.Point]::Empty, $bounds.Size)

$dir = [System.IO.Path]::GetDirectoryName($OutPath)
if (-not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

$bmp.Save($OutPath, [System.Drawing.Imaging.ImageFormat]::Png)
$graphics.Dispose()
$bmp.Dispose()

Write-Output "Screenshot saved to $OutPath ($($bounds.Width)x$($bounds.Height))"
