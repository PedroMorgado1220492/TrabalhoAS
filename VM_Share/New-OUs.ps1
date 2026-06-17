$DomainDN = (Get-ADDomain).DistinguishedName
$OUProjeto = "OU=PROJETO,$DomainDN"
New-ADOrganizationalUnit -Name "PROJETO" -Path $DomainDN -ErrorAction SilentlyContinue
foreach ($ou in @("Utilizadores","Grupos","Admins")) {
    New-ADOrganizationalUnit -Name $ou -Path $OUProjeto -ErrorAction SilentlyContinue
}