$ollama = "$env:LOCALAPPDATA\Programs\Ollama\ollama.exe"

Write-Host "=== Removing large/old models ==="
& $ollama rm gemma3:12b
& $ollama rm llama3.2

Write-Host ""
Write-Host "=== Downloading gemma3:4b ==="
& $ollama pull gemma3:4b

Write-Host ""
Write-Host "=== Downloading qwen2.5-coder:3b ==="
& $ollama pull qwen2.5-coder:3b

Write-Host ""
Write-Host "=== Final model list ==="
& $ollama list
