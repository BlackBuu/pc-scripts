$sep = "---"

Write-Host "=== ADAPTERS ==="
Get-NetAdapter | Where-Object Status -eq 'Up' | Select-Object Name,InterfaceDescription,LinkSpeed,MacAddress | Format-Table -AutoSize

Write-Host "=== DNS ==="
Get-DnsClientServerAddress | Where-Object { $_.AddressFamily -eq 2 -and $_.ServerAddresses.Count -gt 0 } | Select-Object InterfaceAlias,ServerAddresses | Format-Table -AutoSize

Write-Host "=== TCP GLOBAL ==="
netsh int tcp show global

Write-Host "=== PING ==="
"8.8.8.8","1.1.1.1","77.88.8.8" | ForEach-Object {
    $r = Test-Connection $_ -Count 4 -ErrorAction SilentlyContinue
    if ($r) {
        $avg = [math]::Round(($r | Measure-Object ResponseTime -Average).Average,1)
        $min = ($r | Measure-Object ResponseTime -Minimum).Minimum
        $max = ($r | Measure-Object ResponseTime -Maximum).Maximum
        Write-Host "$_ : avg=${avg}ms min=${min}ms max=${max}ms"
    }
}

Write-Host "=== WIFI ==="
netsh wlan show interfaces 2>$null

Write-Host "=== IP ==="
Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.IPAddress -notlike '169.*' -and $_.IPAddress -ne '127.0.0.1' } | Select-Object InterfaceAlias,IPAddress,PrefixLength | Format-Table -AutoSize

Write-Host "=== POWER MGMT ==="
Get-NetAdapterPowerManagement | Select-Object Name,WakeOnMagicPacket,WakeOnPattern,EEELinkAdvertisement | Format-Table -AutoSize
