$found = @()
$searchPaths = @(
    "$env:USERPROFILE",
    "$env:APPDATA",
    "$env:LOCALAPPDATA"
)
foreach ($sp in $searchPaths) {
    Get-ChildItem $sp -Filter "*.json" -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.Name -match "opencode") { $found += $_.FullName }
    }
    Get-ChildItem $sp -Directory -ErrorAction SilentlyContinue | ForEach-Object {
        if ($_.Name -match "opencode") {
            $found += $_.FullName
            Get-ChildItem $_.FullName -ErrorAction SilentlyContinue | ForEach-Object { $found += $_.FullName }
        }
    }
}
$found | ForEach-Object { Write-Host $_ }
