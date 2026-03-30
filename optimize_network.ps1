$ErrorActionPreference = "SilentlyContinue"

Write-Host "=== 1. Power Management (WakeOn / EEE) ==="
# Disable WakeOnMagicPacket, WakeOnPattern on Ethernet
$adapter = Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*Realtek*" -and $_.Status -eq "Up" }
if ($adapter) {
    Disable-NetAdapterPowerManagement -Name $adapter.Name -WakeOnMagicPacket -WakeOnPattern
    Write-Host "WakeOnMagicPacket / WakeOnPattern - DISABLED on $($adapter.Name)"

    # Disable EEE via advanced property
    Set-NetAdapterAdvancedProperty -Name $adapter.Name -RegistryKeyword "EEE" -RegistryValue 0 -ErrorAction SilentlyContinue
    Set-NetAdapterAdvancedProperty -Name $adapter.Name -DisplayName "Energy Efficient Ethernet" -DisplayValue "Disabled" -ErrorAction SilentlyContinue
    Write-Host "EEE (Energy Efficient Ethernet) - DISABLED"
} else {
    Write-Host "Realtek adapter not found or not Up"
}

Write-Host ""
Write-Host "=== 2. Nagle Algorithm disable (low latency for gaming) ==="
# Find interface GUID for Ethernet
$nic = Get-WmiObject Win32_NetworkAdapterConfiguration | Where-Object { $_.IPAddress -like "192.168.31.*" }
if ($nic) {
    $guid = (Get-NetAdapter | Where-Object { $_.InterfaceIndex -eq $nic.InterfaceIndex }).InterfaceGuid
    $regPath = "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces\$guid"
    Set-ItemProperty -Path $regPath -Name "TcpAckFrequency" -Value 1 -Type DWord
    Set-ItemProperty -Path $regPath -Name "TcpNoDelay" -Value 1 -Type DWord
    Set-ItemProperty -Path $regPath -Name "TCPDelAckTicks" -Value 0 -Type DWord
    Write-Host "Nagle Algorithm DISABLED for interface $guid"
} else {
    Write-Host "Could not find main Ethernet interface, trying all..."
    $keys = Get-ChildItem "HKLM:\SYSTEM\CurrentControlSet\Services\Tcpip\Parameters\Interfaces"
    foreach ($key in $keys) {
        $ip = (Get-ItemProperty $key.PSPath -ErrorAction SilentlyContinue).DhcpIPAddress
        if ($ip -like "192.168.*") {
            Set-ItemProperty -Path $key.PSPath -Name "TcpAckFrequency" -Value 1 -Type DWord
            Set-ItemProperty -Path $key.PSPath -Name "TcpNoDelay" -Value 1 -Type DWord
            Set-ItemProperty -Path $key.PSPath -Name "TCPDelAckTicks" -Value 0 -Type DWord
            Write-Host "Nagle disabled on $($key.PSPath)"
        }
    }
}

Write-Host ""
Write-Host "=== 3. DNS -> 1.1.1.1 + 8.8.8.8 ==="
$adapterName = (Get-NetAdapter | Where-Object { $_.InterfaceDescription -like "*Realtek*" -and $_.Status -eq "Up" }).Name
if ($adapterName) {
    Set-DnsClientServerAddress -InterfaceAlias $adapterName -ServerAddresses ("1.1.1.1","8.8.8.8")
    Write-Host "DNS set to 1.1.1.1 / 8.8.8.8 on $adapterName"
}

Write-Host ""
Write-Host "=== 4. QoS - remove 20% bandwidth reserve ==="
$qosPath = "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Psched"
if (-not (Test-Path $qosPath)) { New-Item -Path $qosPath -Force | Out-Null }
Set-ItemProperty -Path $qosPath -Name "NonBestEffortLimit" -Value 0 -Type DWord
Write-Host "QoS bandwidth reserve: 0% (was 20%)"

Write-Host ""
Write-Host "=== 5. TCP Tweaks ==="
# Autotuning already normal, keep it
# Disable timestamps (already disabled, saves overhead)
netsh int tcp set global timestamps=disabled | Out-Null
# RSS (Receive Side Scaling) - ensure enabled
netsh int tcp set global rss=enabled | Out-Null
Write-Host "TCP: timestamps=disabled, RSS=enabled"

# NetworkThrottlingIndex - disable throttling for games
$mmPath = "HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion\Multimedia\SystemProfile"
Set-ItemProperty -Path $mmPath -Name "NetworkThrottlingIndex" -Value 0xffffffff -Type DWord
Write-Host "NetworkThrottlingIndex: throttling DISABLED"

# Gaming priority
Set-ItemProperty -Path "$mmPath\Tasks\Games" -Name "GPU Priority" -Value 8 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path "$mmPath\Tasks\Games" -Name "Priority" -Value 6 -Type DWord -ErrorAction SilentlyContinue
Set-ItemProperty -Path "$mmPath\Tasks\Games" -Name "Scheduling Category" -Value "High" -ErrorAction SilentlyContinue
Write-Host "Gaming task priority: HIGH"

Write-Host ""
Write-Host "=== 6. Flush DNS cache ==="
ipconfig /flushdns | Out-Null
Write-Host "DNS cache flushed"

Write-Host ""
Write-Host "============ DONE ============"
Write-Host "Requires REBOOT to fully apply:"
Write-Host "  - WakeOn / EEE"
Write-Host "  - Nagle Algorithm"
Write-Host "Already active:"
Write-Host "  - DNS: 1.1.1.1 / 8.8.8.8"
Write-Host "  - QoS: 0% reserve"
Write-Host "  - NetworkThrottling: OFF"
