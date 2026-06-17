$csv = "\\DC-SRV-03\AImportar$\Users.txt"
if (-not (Test-Path $csv)) { Write-Error "Ficheiro não encontrado"; exit }
Import-Csv -Path $csv -Delimiter ";" | ForEach-Object {
    $p = @{
        Name = $_.Name
        GivenName = $_.GivenName
        Surname = $_.Surname
        SamAccountName = $_.SamAccountName
        UserPrincipalName = "$($_.SamAccountName)@PDGL.local"
        Path = $_.OU
        AccountPassword = (ConvertTo-SecureString $_.Password -AsPlainText -Force)
        Enabled = $true
        ChangePasswordAtLogon = $true
    }
    New-ADUser @p
}