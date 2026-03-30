# Force clean NVIDIA DXCache
$path = "$env:LOCALAPPDATA\NVIDIA\DXCache"
$glpath = "$env:LOCALAPPDATA\NVIDIA\GLCache"

Write-Host "Stopping GPU-related processes that may lock cache..."

# Files are locked by processes using GPU
Get-ChildItem $path -Force -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        Remove-Item $_.FullName -Force -ErrorAction Stop
        Write-Host "  Deleted: $($_.Name)"
    } catch {
        Write-Host "  Locked: $($_.Name) ($([math]::Round($_.Length/1MB,0)) MB)"
    }
}

if (Test-Path $glpath) {
    Get-ChildItem $glpath -Recurse -Force -ErrorAction SilentlyContinue | ForEach-Object {
        try { Remove-Item $_.FullName -Force -ErrorAction SilentlyContinue } catch {}
    }
    Write-Host "GLCache cleaned"
}

$remaining = (Get-ChildItem $path -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
Write-Host ""
Write-Host "DXCache remaining: $([math]::Round($remaining/1MB, 0)) MB"

$c = Get-CimInstance Win32_LogicalDisk -Filter "DeviceID='C:'"
Write-Host "C: Free = $([math]::Round($c.FreeSpace/1GB, 1)) GB"
