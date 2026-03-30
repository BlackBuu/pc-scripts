Write-Host "=== RAM CHECK ==="
$cs = Get-CimInstance Win32_ComputerSystem
Write-Host "Total RAM: $([math]::Round($cs.TotalPhysicalMemory/1GB, 1)) GB"
Get-CimInstance Win32_PhysicalMemory | ForEach-Object {
    Write-Host "  $($_.DeviceLocator) | $([math]::Round($_.Capacity/1GB))GB | $($_.Speed)MHz | $($_.ConfiguredClockSpeed)MHz configured"
}

Write-Host ""
Write-Host "=== PAGEFILE ==="
Get-CimInstance Win32_PageFileUsage | ForEach-Object {
    Write-Host "  $($_.Name) | Size: $($_.AllocatedBaseSize)MB | Used: $($_.CurrentUsage)MB"
}

Write-Host ""
Write-Host "=== DISK C: SPACE ==="
$c = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$freeGB = [math]::Round($c.FreeSpace/1GB, 1)
$totalGB = [math]::Round($c.Size/1GB, 1)
Write-Host "  C: Free=$freeGB GB / Total=$totalGB GB"

Write-Host ""
Write-Host "=== C: TOP FOLDERS BY SIZE ==="
$folders = @(
    "C:\Windows",
    "C:\Program Files",
    "C:\Program Files (x86)",
    "C:\Users",
    "C:\ProgramData",
    "$env:LOCALAPPDATA\Temp",
    "C:\Windows\Temp",
    "$env:LOCALAPPDATA",
    "$env:APPDATA"
)
foreach ($f in $folders) {
    if (Test-Path $f) {
        try {
            $size = (Get-ChildItem $f -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
            $sizeGB = [math]::Round($size/1GB, 2)
            if ($sizeGB -gt 0.5) {
                Write-Host "  $f = $sizeGB GB"
            }
        } catch {}
    }
}

Write-Host ""
Write-Host "=== PAGEFILE ON C: ? ==="
if (Test-Path "C:\pagefile.sys") {
    $pf = Get-Item "C:\pagefile.sys" -Force
    Write-Host "  C:\pagefile.sys exists, size: $([math]::Round($pf.Length/1GB, 1)) GB"
} else {
    Write-Host "  No pagefile on C:"
}

Write-Host ""
Write-Host "=== FLCLASH LOCATION ==="
$fc = Get-ChildItem -Path "C:\","D:\","E:\" -Recurse -Filter "FlClash*" -ErrorAction SilentlyContinue -Depth 3 | Select-Object -First 5
$fc | ForEach-Object { Write-Host "  $($_.FullName)" }

Write-Host ""
Write-Host "=== AUTOSTART HKCU ==="
Get-ItemProperty 'HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run' -ErrorAction SilentlyContinue |
    Get-Member -MemberType NoteProperty |
    Where-Object { $_.Name -notin @('PSPath','PSParentPath','PSChildName','PSDrive','PSProvider') } |
    ForEach-Object { Write-Host "  $($_.Name)" }

Write-Host ""
Write-Host "=== NETWORK ADAPTERS ==="
Get-NetAdapter | Where-Object Status -eq 'Up' | ForEach-Object {
    Write-Host "  $($_.Name) | $($_.InterfaceDescription) | Speed: $($_.LinkSpeed)"
}
Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object ServerAddresses | ForEach-Object {
    Write-Host "  DNS ($($_.InterfaceAlias)): $($_.ServerAddresses -join ', ')"
}
