Import-Module RemoteDesktop
$Broker = "RDS-SRV-03.PDGL.local"

New-RDSessionCollection -CollectionName "PDGL-Apps" -SessionHost $Broker -ConnectionBroker $Broker
New-RDRemoteApp -CollectionName "PDGL-Apps" -DisplayName "Notepad" -FilePath "C:\Windows\System32\notepad.exe"
New-RDRemoteApp -CollectionName "PDGL-Apps" -DisplayName "Calculadora" -FilePath "C:\Windows\System32\calc.exe"

$cert = New-SelfSignedCertificate -DnsName "pdgl.ctesp.pt","RDS-SRV-03.PDGL.local" -CertStoreLocation "Cert:\LocalMachine\My"
Import-Module WebAdministration
Remove-Item -Path "IIS:\SslBindings\0.0.0.0!443" -Force -ErrorAction SilentlyContinue
New-Item -Path "IIS:\SslBindings\0.0.0.0!443" -Value $cert -Force

Set-RDDeploymentGatewayConfiguration -ConnectionBroker $Broker -GatewayMode Custom -GatewayExternalFqdn "pdgl.ctesp.pt" -BypassLocal $true
Set-RDLicenseConfiguration -ConnectionBroker $Broker -Mode PerUser -LicenseServer $Broker
Set-RDSessionHost -SessionHost $Broker -SecurityLayer 0 -AuthenticationLevel 0
Set-RDSessionCollectionConfiguration -CollectionName "PDGL-Apps" -DisableUserProfileDisk

New-NetFirewallRule -Name "RDWeb" -DisplayName "RD Web Access" -Enabled True -Direction Inbound -Protocol TCP -LocalPort 443 -Action Allow