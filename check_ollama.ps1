# Find ollama
$locations = @(
    "$env:LOCALAPPDATA\Programs\Ollama\ollama.exe",
    "D:\ollama\ollama.exe",
    "C:\Program Files\Ollama\ollama.exe",
    "$env:USERPROFILE\AppData\Local\Programs\Ollama\ollama.exe"
)

$ollamaPath = $null
foreach ($p in $locations) {
    if (Test-Path $p) {
        $ollamaPath = $p
        Write-Host "Found: $p"
        break
    }
}

if ($ollamaPath) {
    & $ollamaPath --version 2>&1
    Write-Host ""
    $item = Get-Item $ollamaPath
    Write-Host "Built: $($item.LastWriteTime)"
    Write-Host ""
    Write-Host "=== Installed models ==="
    & $ollamaPath list 2>&1
} else {
    Write-Host "Ollama not found in standard locations"
    # Search PATH
    $inPath = Get-Command ollama -ErrorAction SilentlyContinue
    if ($inPath) {
        Write-Host "Found in PATH: $($inPath.Source)"
        ollama --version
        ollama list
    }
}

# Check symlink
Write-Host ""
Write-Host "=== Symlink check ==="
$sym = Get-Item "$env:USERPROFILE\.ollama" -Force -ErrorAction SilentlyContinue
if ($sym) {
    Write-Host ".ollama target: $($sym.Target)"
}
