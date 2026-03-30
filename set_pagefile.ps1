$cs = Get-WmiObject Win32_ComputerSystem -EnableAllPrivileges
$cs.AutomaticManagedPagefile = $false
$cs.Put() | Out-Null

# Check existing
$pf = Get-WmiObject Win32_PageFileSetting
if ($pf) {
    Write-Host "Existing pagefiles:"
    $pf | ForEach-Object { Write-Host "  $($_.Name) Init=$($_.InitialSize) Max=$($_.MaximumSize)" }
} else {
    Write-Host "No pagefile settings found, creating D: pagefile..."
    Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{Name='D:\pagefile.sys'; InitialSize=4096; MaximumSize=4096} | Out-Null
}

$pf2 = Get-WmiObject Win32_PageFileSetting
Write-Host "Final settings:"
$pf2 | ForEach-Object { Write-Host "  $($_.Name) $($_.InitialSize)MB - $($_.MaximumSize)MB" }
