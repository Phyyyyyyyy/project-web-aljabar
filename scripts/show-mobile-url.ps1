$localIPv4 = Get-NetIPConfiguration |
    Where-Object { $_.NetAdapter.Status -eq 'Up' -and $_.IPv4DefaultGateway } |
    ForEach-Object { $_.IPv4Address } |
    Where-Object { $_ -and $_.IPAddress -and $_.IPAddress -notlike '169.254.*' } |
    Select-Object -First 1 -ExpandProperty IPAddress

if (-not $localIPv4) {
    Write-Error 'No active LAN IPv4 address with a default gateway was found.'
    exit 1
}

Write-Output "Open on a phone on the same Wi-Fi: http://${localIPv4}:8080"
