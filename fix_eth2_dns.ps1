# Fix Ethernet 2 DNS (by interface description)
$adapter = Get-NetAdapter -Name 'Ethernet 2' -ErrorAction SilentlyContinue
if ($adapter) {
    Write-Host "Found Ethernet 2: $($adapter.InterfaceDescription) Status=$($adapter.Status)"
    Set-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -ServerAddresses @('1.1.1.1','8.8.8.8')
    Write-Host "DNS updated to 1.1.1.1, 8.8.8.8"
    Get-DnsClientServerAddress -InterfaceIndex $adapter.ifIndex -AddressFamily IPv4 | Format-List InterfaceAlias, ServerAddresses
} else {
    Write-Host "Ethernet 2 adapter not found"
}
