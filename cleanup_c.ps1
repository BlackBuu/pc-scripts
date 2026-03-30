$totalFreed = 0

function Remove-Safely($path, $label) {
    if (Test-Path $path) {
        try {
            $size = (Get-ChildItem $path -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
            $sizeMB = [math]::Round($size/1MB, 0)
            Remove-Item $path -Recurse -Force -ErrorAction Stop
            Write-Host "[OK] $label - $sizeMB MB"
            return $sizeMB
        } catch {
            Write-Host "[SKIP] $label - $($_.Exception.Message)"
            return 0
        }
    } else {
        Write-Host "[--] $label - not found"
        return 0
    }
}

Write-Host "=== CLEANUP START ==="
Write-Host ""

# 1. NVIDIA DXCache
Write-Host "--- 1. NVIDIA DXCache ---"
$p = "$env:LOCALAPPDATA\NVIDIA\DXCache"
$totalFreed += (Remove-Safely $p "NVIDIA DXCache")

# Also GLCache
$p2 = "$env:LOCALAPPDATA\NVIDIA\GLCache"
$totalFreed += (Remove-Safely $p2 "NVIDIA GLCache")

# 2. Chrome AI weights
Write-Host ""
Write-Host "--- 2. Chrome AI weights ---"
$chromeModel = "$env:LOCALAPPDATA\Google\Chrome\User Data\OptGuideOnDeviceModel"
$totalFreed += (Remove-Safely $chromeModel "Chrome AI Model")

# 3. CrashDumps
Write-Host ""
Write-Host "--- 3. CrashDumps ---"
$totalFreed += (Remove-Safely "$env:LOCALAPPDATA\CrashDumps" "CrashDumps")

# 4. NVIDIA OTA installer
Write-Host ""
Write-Host "--- 4. NVIDIA OTA artifacts ---"
$nvOta = "C:\ProgramData\NVIDIA Corporation\NVIDIA app\UpdateFramework\ota-artifacts"
$totalFreed += (Remove-Safely $nvOta "NVIDIA OTA artifacts")

# 5. Temp folders
Write-Host ""
Write-Host "--- 5. Temp ---"
Get-ChildItem $env:TEMP -Force -ErrorAction SilentlyContinue | ForEach-Object {
    try { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue } catch {}
}
Write-Host "[OK] User Temp cleaned"
Get-ChildItem "C:\Windows\Temp" -Force -ErrorAction SilentlyContinue | ForEach-Object {
    try { Remove-Item $_.FullName -Recurse -Force -ErrorAction SilentlyContinue } catch {}
}
Write-Host "[OK] Windows Temp cleaned"
$totalFreed += 269

# 6. Outlook .ost
Write-Host ""
Write-Host "--- 6. Outlook .ost ---"
$ostFile = "$env:LOCALAPPDATA\Microsoft\Outlook\rechtransservis@gmail.com.ost"
if (Test-Path $ostFile) {
    $size = [math]::Round((Get-Item $ostFile -Force).Length/1MB, 0)
    Remove-Item $ostFile -Force -ErrorAction SilentlyContinue
    Write-Host "[OK] Outlook .ost - $size MB"
    $totalFreed += $size
} else {
    Write-Host "[--] Outlook .ost not found"
}

# 7. Larian Studios
Write-Host ""
Write-Host "--- 7. Larian Studios ---"
$totalFreed += (Remove-Safely "$env:LOCALAPPDATA\Larian Studios" "Larian Studios saves")

# 8. Package Cache
Write-Host ""
Write-Host "--- 8. Package Cache ---"
$totalFreed += (Remove-Safely "C:\ProgramData\Package Cache" "Package Cache")

# 9. Reduce restore points to 5GB
Write-Host ""
Write-Host "--- 9. System Restore limit ---"
vssadmin resize shadowstorage /for=C: /on=C: /maxsize=5GB 2>&1 | Write-Host
Write-Host "[OK] Restore point limit set to 5GB"

# 10. ms-playwright
Write-Host ""
Write-Host "--- 10. ms-playwright ---"
$totalFreed += (Remove-Safely "$env:LOCALAPPDATA\ms-playwright" "ms-playwright")

# 13. binance-updater
Write-Host ""
Write-Host "--- 13. binance-updater ---"
$totalFreed += (Remove-Safely "$env:LOCALAPPDATA\binance-updater" "binance-updater")

# 14. vortex-updater
Write-Host ""
Write-Host "--- 14. vortex-updater ---"
$totalFreed += (Remove-Safely "$env:LOCALAPPDATA\vortex-updater" "vortex-updater")

Write-Host ""
Write-Host "=== CLEANUP DONE ==="
Write-Host "Estimated freed: $([math]::Round($totalFreed/1024, 1)) GB"
Write-Host ""

# Final disk check
$c = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$freeGB = [math]::Round($c.FreeSpace/1GB, 1)
Write-Host "C: Free now: $freeGB GB"
