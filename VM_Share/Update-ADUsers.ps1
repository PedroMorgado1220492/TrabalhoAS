$users = Get-ADUser -Filter * -SearchBase "OU=PROJETO,DC=PDGL,DC=local" -SearchScope Subtree
foreach ($user in $users) {
    $sam = $user.SamAccountName
    Set-ADUser -Identity $sam `
        -ProfilePath "\\SRV-APP-03\Profiles$\$sam" `
        -HomeDrive "U:" `
        -HomeDirectory "\\SRV-APP-03\UserShares$\$sam"
    Write-Host "Atualizado: $sam"
}