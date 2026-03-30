$bdo = Get-Process -Name "BlackDesert64" -ErrorAction SilentlyContinue
if ($bdo) {
    Write-Host "BlackDesert64:"
    Write-Host "  WorkingSet (RAM):     $([math]::Round($bdo.WorkingSet/1MB,0)) MB"
    Write-Host "  VirtualMemorySize:    $([math]::Round($bdo.VirtualMemorySize64/1MB,0)) MB"
    Write-Host "  PagedMemorySize:      $([math]::Round($bdo.PagedMemorySize64/1MB,0)) MB"
    Write-Host "  NonPagedMemorySize:   $([math]::Round($bdo.NonpagedSystemMemorySize64/1MB,0)) MB"
    Write-Host "  PrivateMemorySize:    $([math]::Round($bdo.PrivateMemorySize64/1MB,0)) MB"
    Write-Host "  Peak WorkingSet:      $([math]::Round($bdo.PeakWorkingSet64/1MB,0)) MB"
} else {
    Write-Host "BlackDesert64 not found"
}

$os = Get-CimInstance Win32_OperatingSystem
$used = [math]::Round(($os.TotalVisibleMemorySize - $os.FreePhysicalMemory)/1MB, 1)
$free = [math]::Round($os.FreePhysicalMemory/1MB, 1)
Write-Host ""
Write-Host "RAM: Used $used GB | Free $free GB"
