$url = "https://www.spacedesk.net/wp-content/uploads/2024/spacedesk_driver_Win_10_64bit_v1.0.54.0.exe"
$out = "$env:USERPROFILE\Downloads\spacedesk_server_setup.exe"
Write-Host "Скачиваю SpaceDesk Server..."
Invoke-WebRequest -Uri $url -OutFile $out -UseBasicParsing
if (Test-Path $out) {
    Write-Host "Скачано: $out"
    Start-Process $out
} else {
    Write-Host "Ошибка скачивания"
}
