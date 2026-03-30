$paths = @(
    "$env:USERPROFILE\.opencode.json",
    "$env:USERPROFILE\.opencode\config.json",
    "$env:APPDATA\opencode\config.json",
    "$env:LOCALAPPDATA\opencode\config.json",
    "$env:USERPROFILE\opencode.json"
)

foreach ($p in $paths) {
    if (Test-Path $p) {
        Write-Host "FOUND: $p"
        Get-Content $p | Select-Object -First 30
    }
}

# Also search for any opencode config
Get-ChildItem "$env:USERPROFILE" -Filter "*opencode*" -ErrorAction SilentlyContinue | Select-Object FullName
