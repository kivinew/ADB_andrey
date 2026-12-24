Get-WmiObject -Class Win32_PnPEntity -Filter "Status = 'Unknown'" | Select-Object FriendlyName,Status | Format-Table -AutoSize
Write-Host "=== all USB devices ==="
Get-PnpDevice | Where-Object {$_.Class -eq "USB"} | Select-Object FriendlyName,Status | Format-Table -AutoSize
