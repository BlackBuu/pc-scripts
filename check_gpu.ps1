Write-Host "=== GPU Info ==="
Get-CimInstance Win32_VideoController | ForEach-Object {
    Write-Host "Name: $($_.Name)"
    Write-Host "VRAM: $([math]::Round($_.AdapterRAM/1GB, 1)) GB"
    Write-Host "Driver: $($_.DriverVersion)"
    Write-Host ""
}

Write-Host "=== CPU Info ==="
$cpu = Get-CimInstance Win32_Processor
Write-Host "CPU: $($cpu.Name)"
Write-Host "Cores: $($cpu.NumberOfCores) / Threads: $($cpu.NumberOfLogicalProcessors)"

Write-Host ""
Write-Host "=== RAM ==="
$cs = Get-CimInstance Win32_ComputerSystem
Write-Host "Total: $([math]::Round($cs.TotalPhysicalMemory/1GB, 1)) GB"
