# Kill all ollama processes
Get-Process -Name "ollama*" -ErrorAction SilentlyContinue | Stop-Process -Force
Write-Host "Ollama stopped"
Start-Sleep -Seconds 2

# Set permanent user env variables - CPU only mode
[Environment]::SetEnvironmentVariable("CUDA_VISIBLE_DEVICES", "-1", "User")
[Environment]::SetEnvironmentVariable("OLLAMA_NUM_GPU", "0", "User")
Write-Host "Env vars set: CUDA_VISIBLE_DEVICES=-1, OLLAMA_NUM_GPU=0"

# Start ollama fresh
Start-Process "$env:LOCALAPPDATA\Programs\Ollama\ollama.exe"
Write-Host "Ollama restarted - now open the app and try again"
