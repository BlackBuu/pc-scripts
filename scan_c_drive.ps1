# Scan C: drive - top-level folders and large consumers
Write-Host "=== C: ROOT FOLDERS ==="
Get-ChildItem "C:\" -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        $size = (Get-ChildItem $_.FullName -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        $sizeGB = [math]::Round($size/1GB, 2)
        if ($sizeGB -ge 0.01) {
            Write-Host ("{0,8:N2} GB  {1}" -f $sizeGB, $_.FullName)
        }
    } catch {}
}

Write-Host ""
Write-Host "=== C:\Users\$env:USERNAME - TOP FOLDERS ==="
Get-ChildItem "C:\Users\$env:USERNAME" -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        $size = (Get-ChildItem $_.FullName -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        $sizeGB = [math]::Round($size/1GB, 2)
        if ($sizeGB -ge 0.1) {
            Write-Host ("{0,8:N2} GB  {1}" -f $sizeGB, $_.FullName)
        }
    } catch {}
}

Write-Host ""
Write-Host "=== AppData\Local - TOP FOLDERS ==="
Get-ChildItem "$env:LOCALAPPDATA" -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        $size = (Get-ChildItem $_.FullName -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        $sizeMB = [math]::Round($size/1MB, 0)
        if ($sizeMB -ge 200) {
            Write-Host ("{0,8} MB  {1}" -f $sizeMB, $_.Name)
        }
    } catch {}
}

Write-Host ""
Write-Host "=== TEMP FOLDERS ==="
$tempPaths = @(
    "$env:TEMP",
    "C:\Windows\Temp"
)
foreach ($t in $tempPaths) {
    if (Test-Path $t) {
        $size = (Get-ChildItem $t -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        Write-Host ("{0,8} MB  {1}" -f ([math]::Round($size/1MB, 0)), $t)
    }
}

Write-Host ""
Write-Host "=== LARGE FILES ON C: (>500MB) ==="
Get-ChildItem "C:\" -Recurse -File -Force -ErrorAction SilentlyContinue |
    Where-Object { $_.Length -gt 500MB -and $_.FullName -notlike "*\Windows\*" -and $_.FullName -notlike "*\WinSxS\*" } |
    Sort-Object Length -Descending |
    Select-Object -First 20 |
    ForEach-Object {
        Write-Host ("{0,8} MB  {1}" -f ([math]::Round($_.Length/1MB, 0)), $_.FullName)
    }

Write-Host ""
Write-Host "=== ProgramData TOP ==="
Get-ChildItem "C:\ProgramData" -Directory -Force -ErrorAction SilentlyContinue | ForEach-Object {
    try {
        $size = (Get-ChildItem $_.FullName -Recurse -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum -ErrorAction SilentlyContinue).Sum
        $sizeMB = [math]::Round($size/1MB, 0)
        if ($sizeMB -ge 200) {
            Write-Host ("{0,8} MB  {1}" -f $sizeMB, $_.Name)
        }
    } catch {}
}
