# Executar no DC-SRV-03
Remove-DnsServerResourceRecord -ZoneName ctesp.pt -Name "omeuservidor" -RRType A -Force -ErrorAction SilentlyContinue
Add-DnsServerResourceRecordA -ZoneName ctesp.pt -Name "omeuservidor" -IPv4Address 192.168.100.4
Write-Host "DNS atualizado: omeuservidor.ctesp.pt → 192.168.100.4" -ForegroundColor Green