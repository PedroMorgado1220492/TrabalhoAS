$DomainName = "PDGL.local"
$DomainUser = "PDGL\Administrator"
$DomainPass = "Pdgl2025!"
$LocalUser  = ".\Admin1"
$LocalPass  = "Admin123"

ipconfig /flushdns | Out-Null; Start-Sleep -Seconds 5
$dc = New-Object System.Management.Automation.PSCredential($DomainUser, (ConvertTo-SecureString $DomainPass -AsPlainText -Force))
$lc = New-Object System.Management.Automation.PSCredential($LocalUser, (ConvertTo-SecureString $LocalPass -AsPlainText -Force))
Add-Computer -DomainName $DomainName -Credential $dc -LocalCredential $lc -Restart -Force