param(
    [string]$OutPath = (Join-Path $PSScriptRoot "..\_Local\screenshots\fortnite_window.png")
)

Add-Type -TypeDefinition @"
using System;
using System.Drawing;
using System.Drawing.Imaging;
using System.Runtime.InteropServices;

public class WinCapture {
    [DllImport("user32.dll")]
    public static extern IntPtr FindWindow(string lpClassName, string lpWindowName);

    [DllImport("user32.dll")]
    public static extern bool GetWindowRect(IntPtr hWnd, out RECT lpRect);

    [DllImport("user32.dll")]
    public static extern IntPtr GetWindowDC(IntPtr hWnd);

    [DllImport("user32.dll")]
    public static extern int ReleaseDC(IntPtr hWnd, IntPtr hDC);

    [DllImport("gdi32.dll")]
    public static extern bool BitBlt(IntPtr hObject, int nXDest, int nYDest, int nWidth, int nHeight, IntPtr hObjectSource, int nXSrc, int nYSrc, int dwRop);

    [DllImport("user32.dll")]
    public static extern bool PrintWindow(IntPtr hwnd, IntPtr hdcBlt, uint nFlags);

    [StructLayout(LayoutKind.Sequential)]
    public struct RECT {
        public int Left;
        public int Top;
        public int Right;
        public int Bottom;
    }

    public static bool CaptureWindow(string windowTitle, string savePath) {
        IntPtr hwnd = FindWindow(null, windowTitle);
        if (hwnd == IntPtr.Zero) {
            Console.WriteLine("Window not found: " + windowTitle);
            return false;
        }

        RECT rect;
        GetWindowRect(hwnd, out rect);
        int width = rect.Right - rect.Left;
        int height = rect.Bottom - rect.Top;
        if (width <= 0 || height <= 0) return false;

        using (Bitmap bmp = new Bitmap(width, height)) {
            using (Graphics g = Graphics.FromImage(bmp)) {
                IntPtr hdc = g.GetHdc();
                // 2 = PW_RENDERFULLCONTENT
                bool ok = PrintWindow(hwnd, hdc, 2);
                if (!ok) {
                    // Fallback to BitBlt
                    IntPtr hdcSrc = GetWindowDC(hwnd);
                    BitBlt(hdc, 0, 0, width, height, hdcSrc, 0, 0, 0x00CC0020);
                    ReleaseDC(hwnd, hdcSrc);
                }
                g.ReleaseHdc(hdc);
            }
            bmp.Save(savePath, ImageFormat.Png);
        }
        Console.WriteLine("Window captured: " + savePath + " (" + width + "x" + height + ")");
        return true;
    }
}
"@ -ReferencedAssemblies System.Drawing

$OutDir = Split-Path -Parent $OutPath
if ($OutDir -and -not (Test-Path $OutDir)) { New-Item -ItemType Directory -Path $OutDir -Force | Out-Null }
[WinCapture]::CaptureWindow("Fortnite  ", $OutPath)
