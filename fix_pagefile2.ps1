# Move pagefile from C: back to D: (4GB fixed)
# Step 1: Disable auto-managed
$cs = Get-WmiObject Win32_ComputerSystem -EnableAllPrivileges
$cs.AutomaticManagedPagefile = $false
$cs.Put() | Out-Null

# Step 2: Remove C: pagefile setting
$pfC = Get-WmiObject -Query "SELECT * FROM Win32_PageFileSetting WHERE Name='C:\\pagefile.sys'"
if ($pfC) {
    $pfC.Delete() | Out-Null
    Write-Host "REMOVED: C:\pagefile.sys setting"
}

# Step 3: Create D: pagefile 4096MB fixed
$pfD = Get-WmiObject -Query "SELECT * FROM Win32_PageFileSetting WHERE Name='D:\\pagefile.sys'"
if ($pfD) {
    $pfD.InitialSize = 4096
    $pfD.MaximumSize = 4096
    $pfD.Put() | Out-Null
    Write-Host "UPDATED: D:\pagefile.sys = 4096MB"
} else {
    Set-WmiInstance -Class Win32_PageFileSetting -Arguments @{
        Name = 'D:\pagefile.sys'
        InitialSize = 4096
        MaximumSize = 4096
    } | Out-Null
    Write-Host "CREATED: D:\pagefile.sys = 4096MB"
}

# Verify
Write-Host ""
Write-Host "=== Settings after change ==="
Get-WmiObject Win32_PageFileSetting | ForEach-Object {
    Write-Host "$($_.Name) : Init=$($_.InitialSize)MB Max=$($_.MaximumSize)MB"
}
Write-Host ""
Write-Host "IMPORTANT: C:\pagefile.sys (32GB) will be DELETED after REBOOT"
Write-Host "After reboot: C: will free ~32GB, D: will have 4GB pagefile"
