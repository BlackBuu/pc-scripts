Get-Process | Where-Object { $_.WorkingSet -gt 10MB } |
    Group-Object Name |
    Select-Object Name,
        @{N='RAM_MB';E={[math]::Round(($_.Group | Measure-Object WorkingSet -Sum).Sum/1MB,0)}},
        @{N='N';E={$_.Count}} |
    Sort-Object RAM_MB -Descending |
    Format-Table -AutoSize
