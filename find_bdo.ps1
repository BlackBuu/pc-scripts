Write-Host "=== BDO processes ==="
Get-Process | Where-Object { $_.Name -like "*Black*" -or $_.Name -like "*Desert*" } | Format-Table Name, Id -AutoSize

Write-Host "=== RAM TOTAL ==="
$os = Get-CimInstance Win32_OperatingSystem
$used = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory)/1MB, 1)
$free = [math]::Round($os.FreePhysicalMemory/1MB, 1)
Write-Host "Used: $used GB | Free: $free GB"

Write-Host "=== TOP 5 RAM ==="
Get-Process | Sort-Object WorkingSet -Descending | Select-Object -First 5 | Format-Table Name, @{N='MB';E={[math]::Round($_.WorkingSet/1MB,0)}} -AutoSize
