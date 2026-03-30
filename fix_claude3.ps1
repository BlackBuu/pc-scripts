# Check permissions on Claude app data folders
$foldersToCheck = @(
    "$env:APPDATA\Claude",
    "$env:LOCALAPPDATA\AnthropicClaude",
    "$env:APPDATA\claude-code",
    "D:\ollama"
)

foreach ($f in $foldersToCheck) {
    if (Test-Path $f) {
        $acl = Get-Acl $f
        $userAccess = $acl.Access | Where-Object { $_.IdentityReference -like "*$env:USERNAME*" }
        Write-Host "Folder: $f"
        Write-Host "  Owner: $($acl.Owner)"
        if ($userAccess) {
            Write-Host "  User access: $($userAccess.FileSystemRights)"
        } else {
            Write-Host "  !! NO USER ACCESS - this may be the problem !!"
            # Fix permissions
            Write-Host "  Fixing..."
            $rule = New-Object System.Security.AccessControl.FileSystemAccessRule(
                $env:USERNAME, "FullControl", "ContainerInherit,ObjectInherit", "None", "Allow"
            )
            $acl.SetAccessRule($rule)
            Set-Acl $f $acl
            Write-Host "  Fixed!"
        }
        Write-Host ""
    }
}
