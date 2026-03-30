Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses ("1.1.1.1","8.8.8.8")
Write-Host "DNS set on Ethernet: 1.1.1.1 / 8.8.8.8"
Get-DnsClientServerAddress -InterfaceAlias "Ethernet" -AddressFamily IPv4 | Select-Object InterfaceAlias,ServerAddresses
