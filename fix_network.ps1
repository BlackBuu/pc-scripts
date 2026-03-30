# Fix DNS on Ethernet 2
Write-Host "=== Fixing DNS on Ethernet 2 ==="
$adapter = Get-NetAdapter | Where-Object { $_.Name -eq 'Ethernet 2' -and $_.Status -eq 'Up' }
if ($adapter) {
    Set-DnsClientServerAddress -InterfaceAlias 'Ethernet 2' -ServerAddresses @('1.1.1.1','8.8.8.8')
    Write-Host "Ethernet 2 DNS set to 1.1.1.1, 8.8.8.8"
} else {
    Write-Host "Ethernet 2 not found or not active, skipping"
}

# Optimize TCP settings for gaming/low latency
Write-Host ""
Write-Host "=== TCP Optimizations ==="

# Enable TCP autotuning
netsh int tcp set global autotuninglevel=normal
Write-Host "TCP autotuning: normal"

# Disable Nagle's algorithm via registry (reduces latency for gaming)
$tcpPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
$interfaces = Get-ChildItem $tcpPath
foreach ($iface in $interfaces) {
    $ip = (Get-ItemProperty $iface.PSPath -Name DhcpIPAddress -ErrorAction SilentlyContinue).DhcpIPAddress
    $ip2 = (Get-ItemProperty $iface.PSPath -Name IPAddress -ErrorAction SilentlyContinue).IPAddress
    if ($ip -or $ip2) {
        Set-ItemProperty -Path $iface.PSPath -Name TcpAckFrequency -Value 1 -Type DWord -ErrorAction SilentlyContinue
        Set-ItemProperty -Path $iface.PSPath -Name TCPNoDelay -Value 1 -Type DWord -ErrorAction SilentlyContinue
        Write-Host "  Interface $($iface.PSChildName): TcpAckFrequency=1, TCPNoDelay=1"
    }
}

# Disable Large Send Offload (can cause latency)
Get-NetAdapterLso | Where-Object { $_.V1IPv4Enabled -or $_.IPv4Enabled -or $_.IPv6Enabled } | ForEach-Object {
    Disable-NetAdapterLso -Name $_.Name -ErrorAction SilentlyContinue
    Write-Host "  LSO disabled on: $($_.Name)"
}

# Network throttling index (disable throttling)
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name NetworkThrottlingIndex -Value 0xFFFFFFFF -Type DWord
Write-Host "Network throttling disabled"

# System responsiveness (games get more CPU priority)
Set-ItemProperty -Path "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile" -Name SystemResponsiveness -Value 0 -Type DWord
Write-Host "SystemResponsiveness set to 0 (max priority for games)"

Write-Host ""
Write-Host "=== Final DNS Check ==="
Get-DnsClientServerAddress -AddressFamily IPv4 | Where-Object { $_.ServerAddresses.Count -gt 0 } | ForEach-Object {
    Write-Host "  $($_.InterfaceAlias): $($_.ServerAddresses -join ', ')"
}

Write-Host ""
Write-Host "=== Done ==="
Write-Host "Restart needed for TCP registry changes to take effect."
