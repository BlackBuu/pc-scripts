$installed = Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*' -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -like '*SpaceDesk*' }
if ($installed) {
    Write-Host "SpaceDesk уже установлен: $($installed.DisplayVersion)"
} else {
    Write-Host "SpaceDesk не установлен"
}
