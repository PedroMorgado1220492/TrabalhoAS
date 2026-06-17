New-ADOrganizationalUnit -Name "Servidores" -Path "DC=PDGL,DC=local" -ErrorAction SilentlyContinue
foreach ($s in @("SRV-APP-03","RDS-SRV-03")) {
    $c = Get-ADComputer -Identity $s
    Move-ADObject -Identity $c.DistinguishedName -TargetPath "OU=Servidores,DC=PDGL,DC=local"
}
$ou = "OU=Servidores,DC=PDGL,DC=local"
New-GPLink -Guid (Get-GPO -Name "GPO-Restrict-Shutdown").Id -Target $ou
New-GPLink -Guid (Get-GPO -Name "GPO-LogonWarning").Id -Target $ou