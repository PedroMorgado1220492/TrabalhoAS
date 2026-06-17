# Executar no DC-SRV-03
$vpnUsers = Get-ADGroupMember -Identity "VPN_Users"
foreach ($user in $vpnUsers) {
    Set-ADUser -Identity $user.SamAccountName -Replace @{msNPAllowDialin=$true}
    Write-Host "Permissão VPN atribuída a $($user.SamAccountName)" -ForegroundColor Green
}