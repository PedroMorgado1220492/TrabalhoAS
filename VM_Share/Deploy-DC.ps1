<#
.SINOPSE
    Script de deploy inicial do Domain Controller DC-SRV-03.
.DESCRIÇÃO
    Instala AD DS, DNS e DHCP, promove a DC no domínio PDGL.local,
    configura forwarders DNS, scope DHCP e partilhas de rede.
    Grupo 03 - Pedro, Dinis, Guilherme, Leonardo.
.NOTAS
    Executar como Administrador.
    O servidor será reiniciado automaticamente durante a promoção.
#>

# ======================== CONFIGURAÇÕES ========================
$DomainName = "PDGL.local"
$NetBIOSName = "PDGL"
$SafeModePassword = ConvertTo-SecureString "PdglSafe2025!" -AsPlainText -Force
$IPAddress = "192.168.100.3"
$Gateway = "192.168.100.1"          # Host atua como gateway em laboratório
$DnsServer = "192.168.100.3"
$ScopeID = "192.168.100.0"
$StartRange = "192.168.100.100"
$EndRange = "192.168.100.219"
$ExclusionStart = "192.168.100.20"
$ExclusionEnd = "192.168.100.50"
$DHCPRouter = "192.168.100.254"     # Router lógico, como especificado no enunciado
$DHCPDnsServer = "192.168.100.3"

# ======================== FUNÇÕES DE APOIO ========================
function Write-Step {
    param([string]$Message)
    Write-Host "`n[$(Get-Date -Format 'HH:mm:ss')] $Message" -ForegroundColor Cyan
}

function Write-ErrorStep {
    param([string]$Message)
    Write-Host "ERRO: $Message" -ForegroundColor Red
}

# ======================== 1. INSTALAR FUNÇÕES ========================
Write-Step "Instalar funções AD DS, DNS e DHCP..."
try {
    Install-WindowsFeature -Name AD-Domain-Services, DNS, DHCP -IncludeManagementTools -ErrorAction Stop
    Write-Host "Funções instaladas com sucesso." -ForegroundColor Green
}
catch {
    Write-ErrorStep "Falha na instalação das funções: $_"
    exit 1
}

# ======================== 2. PROMOVER A DOMAIN CONTROLLER ========================
Write-Step "Promover servidor a Domain Controller ($DomainName)..."
try {
    Import-Module ADDSDeployment -Force
    Install-ADDSForest `
        -DomainName $DomainName `
        -DomainNetbiosName $NetBIOSName `
        -SafeModeAdministratorPassword $SafeModePassword `
        -InstallDns:$true `
        -NoRebootOnCompletion:$false `
        -Force:$true
    # O servidor reinicia automaticamente neste ponto.
}
catch {
    Write-ErrorStep "Falha na promoção: $_"
    exit 1
}

# ======================== 3. CONFIGURAR DNS E DHCP (após reboot) ========================
if ((Get-WindowsFeature -Name AD-Domain-Services).InstallState -eq 'Installed') {
    Write-Step "Configurar forwarders DNS..."
    try {
        Add-DnsServerForwarder -IPAddress "8.8.8.8", "8.8.4.4" -PassThru
        Write-Host "Forwarders configurados." -ForegroundColor Green
    }
    catch {
        Write-ErrorStep "Forwarders: $_"
    }

    Write-Step "Configurar DHCP Scope..."
    try {
        Start-Sleep -Seconds 10  # aguardar estabilização do AD

        # Criar scope se não existir
        if (-not (Get-DhcpServerV4Scope -ScopeId $ScopeID -ErrorAction SilentlyContinue)) {
            Add-DhcpServerV4Scope -Name "PDGL-Scope" -StartRange $StartRange -EndRange $EndRange -SubnetMask 255.255.255.0 -State Active -ErrorAction Stop
        }

        # Configurar opções do scope
        Set-DhcpServerV4OptionValue -ScopeId $ScopeID -Router $DHCPRouter
        Set-DhcpServerV4OptionValue -ScopeId $ScopeID -DnsServer $DHCPDnsServer

        # Exclusão para impressoras
        if (-not (Get-DhcpServerV4ExclusionRange -ScopeId $ScopeID -ErrorAction SilentlyContinue | Where-Object { $_.StartRange -eq $ExclusionStart })) {
            Add-DhcpServerV4ExclusionRange -ScopeId $ScopeID -StartRange $ExclusionStart -EndRange $ExclusionEnd
        }

        # Autorizar DHCP no AD (com retry)
        $retry = 0
        while ($retry -lt 5) {
            try {
                Add-DhcpServerInDC -DnsName "DC-SRV-03.$DomainName" -IPAddress $IPAddress -ErrorAction Stop
                break
            }
            catch {
                $retry++
                Start-Sleep -Seconds 5
            }
        }
        if ($retry -ge 5) { throw "Não foi possível autorizar o DHCP após várias tentativas." }

        Write-Host "DHCP configurado com sucesso." -ForegroundColor Green
    }
    catch {
        Write-ErrorStep "DHCP: $_"
    }

    # ======================== 4. CRIAR PARTILHAS ========================
    Write-Step "Criar pastas e partilhas de scripts..."
    try {
        New-Item -Path "C:\Scripts" -ItemType Directory -Force -ErrorAction SilentlyContinue
        New-Item -Path "C:\AImportar" -ItemType Directory -Force -ErrorAction SilentlyContinue

        New-SmbShare -Name "Scripts$" -Path "C:\Scripts" -FullAccess "PDGL\Domain Admins" -ErrorAction Stop
        New-SmbShare -Name "AImportar$" -Path "C:\AImportar" -FullAccess "PDGL\Domain Admins" -ErrorAction Stop

        Write-Host "Partilhas criadas: \\$env:COMPUTERNAME\Scripts$ e \\$env:COMPUTERNAME\AImportar$" -ForegroundColor Green
    }
    catch {
        Write-ErrorStep "Partilhas: $_"
    }

    Write-Step "Deploy concluído! Infraestrutura base pronta." -ForegroundColor Yellow
}
else {
    Write-Host "O servidor ainda não é DC. Promoção pendente." -ForegroundColor Yellow
}