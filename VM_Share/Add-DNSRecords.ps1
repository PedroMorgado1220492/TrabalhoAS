<#
.SINOPSE
    Cria zona ctesp.pt e adiciona registos A e CNAME.
.DESCRIÇÃO
    Executar no Domain Controller. Cria a zona primária e preenche os registos.
    Grupo 03 – Elemento 3.
#>

$ZoneName = "ctesp.pt"
$TargetIP = "192.168.100.3"
$TargetHost = "omeuservidor.ctesp.pt"

# Criar a zona primária (se não existir)
Write-Host "Criar zona $ZoneName..." -ForegroundColor Cyan
if (-not (Get-DnsServerZone -Name $ZoneName -ErrorAction SilentlyContinue)) {
    Add-DnsServerPrimaryZone -Name $ZoneName -ReplicationScope "Forest" -DynamicUpdate "Secure"
    Write-Host "Zona $ZoneName criada." -ForegroundColor Green
} else {
    Write-Host "Zona já existe." -ForegroundColor Yellow
}

# Registos
Write-Host "Adicionar registos..." -ForegroundColor Cyan

# A record omeuservidor
Add-DnsServerResourceRecordA -ZoneName $ZoneName -Name "omeuservidor" -IPv4Address $TargetIP -ErrorAction SilentlyContinue

# CNAME records
$CNAMEs = @{
    "pdgl" = $TargetHost
    "www"  = $TargetHost
    "vpn"  = $TargetHost
    "portal" = $TargetHost
}
foreach ($cname in $CNAMEs.Keys) {
    Add-DnsServerResourceRecordCName -ZoneName $ZoneName -Name $cname -HostNameAlias $TargetHost -ErrorAction SilentlyContinue
    Write-Host "  CNAME $cname.$ZoneName → $TargetHost" -ForegroundColor Green
}

Write-Host "Registos DNS criados com sucesso." -ForegroundColor Green