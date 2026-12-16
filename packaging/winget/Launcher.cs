using System;
using System.Diagnostics;
using System.IO;
using System.Reflection;
using System.Runtime.InteropServices;
using System.Text;
using Microsoft.Win32.SafeHandles;

// WinGet may invoke this executable via a symlink in its Links directory.
// Resolve the real package root before loading the adjacent PowerShell script.
internal static class Launcher {
    [DllImport("kernel32.dll", CharSet = CharSet.Unicode, SetLastError = true)]
    private static extern uint GetFinalPathNameByHandle(SafeFileHandle file, StringBuilder path, uint size, uint flags);

    private static string ResolveExecutable() {
        using (var stream = new FileStream(Assembly.GetExecutingAssembly().Location, FileMode.Open, FileAccess.Read, FileShare.ReadWrite | FileShare.Delete)) {
            var buffer = new StringBuilder(32768);
            uint length = GetFinalPathNameByHandle(stream.SafeFileHandle, buffer, (uint)buffer.Capacity, 0);
            if (length == 0 || length >= buffer.Capacity) throw new IOException("Cannot resolve package executable path.");
            string path = buffer.ToString();
            if (path.StartsWith(@"\\?\UNC\", StringComparison.OrdinalIgnoreCase)) return @"\\" + path.Substring(8);
            if (path.StartsWith(@"\\?\", StringComparison.Ordinal)) return path.Substring(4);
            return path;
        }
    }

    // Encode an argv element using the Windows CRT quoting rules, without cmd.exe.
    private static string Quote(string value) {
        var b = new StringBuilder("\"");
        int slashes = 0;
        foreach (char ch in value) {
            if (ch == '\\') { slashes++; continue; }
            if (ch == '"') b.Append('\\', slashes * 2 + 1);
            else b.Append('\\', slashes);
            b.Append(ch);
            slashes = 0;
        }
        b.Append('\\', slashes * 2);
        return b.Append('"').ToString();
    }

    public static int Main(string[] args) {
        try {
            string root = Path.GetDirectoryName(ResolveExecutable());
            string script = Path.Combine(root, @"scripts\windows\cah.ps1");
            if (!File.Exists(Path.Combine(root, ".cah-winget-version")) || !File.Exists(script))
                throw new IOException("Incomplete WinGet package; reinstall the original distribution.");
            var command = new StringBuilder("-NoProfile -ExecutionPolicy Bypass -File ").Append(Quote(script));
            foreach (string arg in args) command.Append(' ').Append(Quote(arg));
            var psi = new ProcessStartInfo {
                FileName = Path.Combine(Environment.SystemDirectory, @"WindowsPowerShell\v1.0\powershell.exe"),
                Arguments = command.ToString(),
                UseShellExecute = false
            };
            using (Process child = Process.Start(psi)) {
                child.WaitForExit();
                return child.ExitCode;
            }
        } catch (Exception ex) {
            Console.Error.WriteLine("cah: " + ex.Message);
            return 1;
        }
    }
}
