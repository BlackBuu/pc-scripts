Write-Host "=== CPU ==="
$cpu = Get-CimInstance Win32_Processor
Write-Host "Модель: $($cpu.Name)"
$cpuLoad = (Get-CimInstance Win32_Processor).LoadPercentage
Write-Host "Загрузка: $cpuLoad%"

Write-Host ""
Write-Host "=== RAM ==="
$os = Get-CimInstance Win32_OperatingSystem
$totalRAM = [math]::Round($os.TotalVisibleMemorySize/1MB, 1)
$freeRAM = [math]::Round($os.FreePhysicalMemory/1MB, 1)
$usedRAM = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory)/1MB, 1)
$ramPct = [math]::Round(($usedRAM/$totalRAM)*100, 0)
Write-Host "Всего: ${totalRAM} GB"
Write-Host "Используется: ${usedRAM} GB ($ramPct%)"
Write-Host "Свободно: ${freeRAM} GB"

Write-Host ""
Write-Host "=== GPU ==="
$gpu = Get-CimInstance Win32_VideoController | Where-Object { $_.Name -notlike "*Basic*" -and $_.Name -notlike "*Microsoft*" }
Write-Host "GPU: $($gpu.Name)"
Write-Host "VRAM: $([math]::Round($gpu.AdapterRAM/1GB, 1)) GB"

Write-Host ""
Write-Host "=== ТОП процессов по CPU ==="
Get-Process | Sort-Object CPU -Descending | Select-Object -First 10 | Format-Table Name, CPU, WorkingSet -AutoSize

Write-Host ""
Write-Host "=== ТОП процессов по RAM ==="
Get-Process | Sort-Object WorkingSet -Descending | Select-Object -First 10 | Format-Table Name, @{N='RAM(MB)';E={[math]::Round($_.WorkingSet/1MB,0)}}, CPU -AutoSize
