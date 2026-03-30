# Find Claude shortcut and check/fix admin flag
$shortcuts = @(
    "$env:USERPROFILE\Desktop\Claude.lnk",
    "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Claude.lnk",
    "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Anthropic\Claude.lnk"
)

foreach ($path in $shortcuts) {
    if (Test-Path $path) {
        Write-Host "Found shortcut: $path"
        $bytes = [System.IO.File]::ReadAllBytes($path)
        # Check byte 0x15 bit 5 for RunAsAdmin flag
        if ($bytes[0x15] -band 0x20) {
            Write-Host "  -> RunAsAdmin flag IS SET - fixing..."
            $bytes[0x15] = $bytes[0x15] -band (-bnot 0x20)
            [System.IO.File]::WriteAllBytes($path, $bytes)
            Write-Host "  -> Fixed!"
        } else {
            Write-Host "  -> RunAsAdmin flag is NOT set"
        }
    }
}

# Also check exe compatibility flags in registry
$regPath = "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
$claudeExe = "$env:LOCALAPPDATA\AnthropicClaude\claude.exe"
if (Test-Path $regPath) {
    $val = Get-ItemProperty $regPath -ErrorAction SilentlyContinue
    $val.PSObject.Properties | Where-Object { $_.Name -like "*claude*" -or $_.Name -like "*Claude*" } | ForEach-Object {
        Write-Host "Registry compat flag: $($_.Name) = $($_.Value)"
        if ($_.Value -like "*RUNASADMIN*") {
            Write-Host "  -> Removing RUNASADMIN from registry..."
            Remove-ItemProperty $regPath -Name $_.Name -ErrorAction SilentlyContinue
            Write-Host "  -> Done!"
        }
    }
}

Write-Host ""
Write-Host "Check complete. Try launching Claude normally now."
