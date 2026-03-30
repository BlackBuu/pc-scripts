# 1. RAM
Write-Host "=== RAM ==="
Get-CimInstance Win32_PhysicalMemory | ForEach-Object {
    Write-Host "$($_.DeviceLocator): $([math]::Round($_.Capacity/1GB))GB @ $($_.Speed)MHz"
}

# 2. C: disk
Write-Host ""
Write-Host "=== DISK C: ==="
$c = Get-PSDrive C
$used = [math]::Round($c.Used/1GB, 1)
$free = [math]::Round($c.Free/1GB, 1)
Write-Host "Used: $used GB | Free: $free GB"

# 3. Pagefile
Write-Host ""
Write-Host "=== PAGEFILE ==="
Get-CimInstance Win32_PageFileUsage | ForEach-Object {
    Write-Host "Runtime: $($_.Name) = $($_.AllocatedBaseSize)MB used=$($_.CurrentUsage)MB"
}
Get-WmiObject Win32_PageFileSetting | ForEach-Object {
    Write-Host "Setting: $($_.Name) Init=$($_.InitialSize) Max=$($_.MaximumSize)"
}

# 4. Big files on C:
Write-Host ""
Write-Host "=== BIG ITEMS ON C: ==="
$items = @("C:\pagefile.sys","C:\hiberfil.sys","C:\swapfile.sys")
foreach ($f in $items) {
    if (Test-Path $f) {
        $sz = [math]::Round((Get-Item $f -Force).Length/1GB, 2)
        Write-Host "$f : $sz GB"
    }
}
$tempC = (Get-ChildItem "C:\Windows\Temp" -Recurse -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
$tempU = (Get-ChildItem "$env:TEMP" -Recurse -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
$wu = (Get-ChildItem "C:\Windows\SoftwareDistribution\Download" -Recurse -ErrorAction SilentlyContinue | Measure-Object Length -Sum).Sum
Write-Host "C:\Windows\Temp: $([math]::Round($tempC/1GB,2)) GB"
Write-Host "User Temp: $([math]::Round($tempU/1GB,2)) GB"
Write-Host "Windows Update cache: $([math]::Round($wu/1GB,2)) GB"

# 5. FlClash
Write-Host ""
Write-Host "=== FlClash ==="
$run = Get-ItemProperty "HKCU:\SOFTWARE\Microsoft\Windows\CurrentVersion\Run" -ErrorAction SilentlyContinue
$run.PSObject.Properties | Where-Object { $_.Name -match -join('clash','|','Clash') } | ForEach-Object { Write-Host "Autorun: $($_.Name) = $($_.Value)" }
$searchPaths = @(
    "$env:LOCALAPPDATA\Programs\FlClashX",
    "$env:LOCALAPPDATA\FlClashX",
    "C:\Program Files\FlClashX",
    "D:\FlClashX",
    "D:\Games Fast\FlClashX"
)
foreach ($p in $searchPaths) {
    if (Test-Path $p) {
        Write-Host "Found dir: $p"
        Get-ChildItem $p -Filter "*.exe" | Select-Object FullName
    }
}
