# Find Claude exe
$paths = @(
    "$env:LOCALAPPDATA\AnthropicClaude\claude.exe",
    "$env:LOCALAPPDATA\Programs\Claude\claude.exe",
    "$env:PROGRAMFILES\Claude\claude.exe"
)

foreach ($p in $paths) {
    if (Test-Path $p) {
        Write-Host "Claude exe: $p"
        # Check ACL
        $acl = Get-Acl $p
        Write-Host "Owner: $($acl.Owner)"
    }
}

# Check registry compat layers for all Claude related
$regPaths = @(
    "HKCU:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers",
    "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\AppCompatFlags\Layers"
)
foreach ($r in $regPaths) {
    if (Test-Path $r) {
        $props = Get-ItemProperty $r -ErrorAction SilentlyContinue
        $props.PSObject.Properties | Where-Object { $_.Name -like "*nthropic*" -or $_.Name -like "*laude*" } | ForEach-Object {
            Write-Host "Compat: $($_.Name) = $($_.Value)"
        }
    }
}

# Check if process needs elevation - look at manifest
Write-Host ""
Write-Host "Checking desktop shortcut admin flag manually..."
$desk = "$env:USERPROFILE\Desktop\Claude.lnk"
if (Test-Path $desk) {
    $bytes = [System.IO.File]::ReadAllBytes($desk)
    Write-Host "Desktop shortcut byte 0x15: $($bytes[0x15])"
    Write-Host "RunAsAdmin bit: $(($bytes[0x15] -band 0x20) -ne 0)"
}
