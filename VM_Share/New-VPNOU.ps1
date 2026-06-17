New-ADOrganizationalUnit -Name "VPN" -Path "OU=PROJETO,DC=PDGL,DC=local" -ErrorAction SilentlyContinue
Move-ADObject -Identity "CN=UserA03,OU=Utilizadores,OU=PROJETO,DC=PDGL,DC=local" -TargetPath "OU=VPN,OU=PROJETO,DC=PDGL,DC=local"
Move-ADObject -Identity "CN=UserB03,OU=Utilizadores,OU=PROJETO,DC=PDGL,DC=local" -TargetPath "OU=VPN,OU=PROJETO,DC=PDGL,DC=local"
Add-ADGroupMember -Identity "VPN_Users" -Members "UserA03","UserB03"