$os = Get-CimInstance Win32_OperatingSystem
$totalGB = [math]::Round($os.TotalVisibleMemorySize/1MB, 1)
$freeGB = [math]::Round($os.FreePhysicalMemory/1MB, 1)
$usedGB = [math]::Round($totalGB - $freeGB, 1)
$ramPct = [math]::Round(($usedGB/$totalGB)*100, 0)

Write-Host "RAM Total: $totalGB GB"
Write-Host "RAM Used:  $usedGB GB / $ramPct pct"
Write-Host "RAM Free:  $freeGB GB"
Write-Host ""
Write-Host "--- Top processes by RAM ---"
Get-Process | Where-Object { $_.WorkingSet -gt 50MB } |
    Sort-Object WorkingSet -Descending |
    Select-Object Name, @{N='RAM_MB';E={[math]::Round($_.WorkingSet/1MB,0)}} |
    Format-Table -AutoSize

Write-Host "--- Groups ---"
Get-Process | Where-Object { $_.WorkingSet -gt 20MB } |
    Group-Object Name |
    Select-Object Name,
        @{N='RAM_MB';E={[math]::Round(($_.Group | Measure-Object WorkingSet -Sum).Sum/1MB,0)}},
        @{N='N';E={$_.Count}} |
    Sort-Object RAM_MB -Descending |
    Select-Object -First 20 |
    Format-Table -AutoSize

$ag = [math]::Round($freeGB - 2.5, 1)
$ab = [math]::Round($freeGB - 4.5, 1)
Write-Host "--- Ollama forecast ---"
Write-Host "Free now:       $freeGB GB"
Write-Host "After gemma4b:  $ag GB"
Write-Host "After both:     $ab GB"
