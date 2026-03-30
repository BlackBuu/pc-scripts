$c = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
$freeGB = [math]::Round($c.FreeSpace/1GB, 1)
$totalGB = [math]::Round($c.Size/1GB, 1)
Write-Host "C: Free=$freeGB GB / Total=$totalGB GB"

# Check what was cleaned
$checks = @(
    "$env:LOCALAPPDATA\NVIDIA\DXCache",
    "$env:LOCALAPPDATA\Google\Chrome\User Data\OptGuideOnDeviceModel",
    "$env:LOCALAPPDATA\CrashDumps",
    "$env:LOCALAPPDATA\Microsoft\Outlook\rechtransservis@gmail.com.ost",
    "$env:LOCALAPPDATA\Larian Studios",
    "$env:LOCALAPPDATA\ms-playwright",
    "$env:LOCALAPPDATA\binance-updater",
    "$env:LOCALAPPDATA\vortex-updater",
    "C:\ProgramData\Package Cache",
    "C:\ProgramData\NVIDIA Corporation\NVIDIA app\UpdateFramework\ota-artifacts"
)
Write-Host ""
Write-Host "Cleanup status:"
foreach ($p in $checks) {
    if (Test-Path $p) {
        $s = (Get-ChildItem $p -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        Write-Host "  EXISTS ($([math]::Round($s/1MB,0)) MB): $p"
    } else {
        Write-Host "  GONE: $p"
    }
}
