# Fix pagefile: remove C:, set D: 4096MB fixed
$old = Get-WmiObject Win32_PageFileSetting | Where-Object { $_.Name -like 'C:*' }
if ($old) {
    $old.Delete()
    Write-Host "C:\pagefile.sys удалён из настроек"
}

# Set D: pagefile
$existing = Get-WmiObject Win32_PageFileSetting | Where-Object { $_.Name -like 'D:*' }
if ($existing) {
    $existing.InitialSize = 4096
    $existing.MaximumSize = 4096
    $existing.Put() | Out-Null
    Write-Host "D:\pagefile.sys обновлён: 4096MB фиксированный"
} else {
    Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{Name='D:\pagefile.sys'; InitialSize=4096; MaximumSize=4096} | Out-Null
    Write-Host "D:\pagefile.sys создан: 4096MB фиксированный"
}

Write-Host ""
Write-Host "Итог: после перезагрузки:"
Write-Host "  - D:\pagefile.sys = 4GB (вместо 32GB)"
Write-Host "  - Освободится ~28 GB на D:"
Write-Host ""
Write-Host "Текущие настройки:"
Get-WmiObject Win32_PageFileSetting | Format-List Name, InitialSize, MaximumSize
