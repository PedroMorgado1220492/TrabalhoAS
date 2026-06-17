<#
.SINOPSE
    Cria e configura todas as GPOs do projeto.
.DESCRIÇÃO
    - Password Policy (Default Domain Policy)
    - Restrições para Basic_Users
    - Restrições de encerramento em servidores
    - IT Managers (instalar mas não desinstalar)
    - Mensagem de aviso em servidores
    - Redirecionamento de fuso horário para RDS_Users
    - Script de logon para todos os utilizadores
    Grupo 03 – Elemento 3.
#>

Import-Module GroupPolicy -Force

Set-ADDefaultDomainPasswordPolicy -Identity "PDGL.local" -MinPasswordLength 6 -PasswordHistoryCount 10 -ComplexityEnabled $true -MaxPasswordAge "60.00:00:00" -ReversibleEncryptionEnabled $false

function New-GPOLink {
    param([string]$Name, [string]$OU, [string]$LinkEnabled = "Yes")
    $gpo = Get-GPO -Name $Name -ErrorAction SilentlyContinue
    if (-not $gpo) { $gpo = New-GPO -Name $Name }
    $inheritance = Get-GPInheritance -Target $OU
    if (-not ($inheritance.GpoLinks | Where-Object { $_.DisplayName -eq $Name })) {
        New-GPLink -Guid $gpo.Id -Target $OU -LinkEnabled $LinkEnabled | Out-Null
    }
    return $gpo
}

# 1. Restrições Basic_Users
$gpoBasic = New-GPOLink -Name "GPO-Restricoes-BasicUsers" -OU "OU=Utilizadores,OU=PROJETO,DC=PDGL,DC=local"
Set-GPRegistryValue -Name $gpoBasic.DisplayName -Key "HKEY_CURRENT_USER\Software\Microsoft\Windows\CurrentVersion\Policies\Explorer" -ValueName "NoControlPanel" -Type DWord -Value 1
Set-GPRegistryValue -Name $gpoBasic.DisplayName -Key "HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\Network Connections" -ValueName "NC_ShowSharedAccessUI" -Type DWord -Value 0
Set-GPRegistryValue -Name $gpoBasic.DisplayName -Key "HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\Network Connections" -ValueName "NC_LanProperties" -Type DWord -Value 0
Set-GPRegistryValue -Name $gpoBasic.DisplayName -Key "HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\Network Connections" -ValueName "NC_EnableAdmin" -Type DWord -Value 0

# 2. Restringir encerramento em servidores
$gpoShutdown = New-GPOLink -Name "GPO-Restrict-Shutdown" -OU "OU=Domain Controllers,DC=PDGL,DC=local"
Set-GPRegistryValue -Name $gpoShutdown.DisplayName -Key "HKEY_LOCAL_MACHINE\Software\Microsoft\Windows\CurrentVersion\Policies\System" -ValueName "NoClose" -Type DWord -Value 1

# 3. IT Managers – instalar mas não desinstalar
$gpoIT = New-GPOLink -Name "GPO-ITManagers-Install" -OU "DC=PDGL,DC=local"
Set-GPRegistryValue -Name $gpoIT.DisplayName -Key "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows\Installer" -ValueName "AlwaysInstallElevated" -Type DWord -Value 1
Set-GPPermissions -Name $gpoIT.DisplayName -TargetName "Authenticated Users" -TargetType Group -PermissionLevel None -Confirm:$false
Set-GPPermissions -Name $gpoIT.DisplayName -TargetName "GestoresTI" -TargetType Group -PermissionLevel GpoApply -Confirm:$false

# 4. Mensagem de aviso
$gpoWarn = New-GPOLink -Name "GPO-LogonWarning" -OU "OU=Domain Controllers,DC=PDGL,DC=local"
Set-GPRegistryValue -Name $gpoWarn.DisplayName -Key "HKEY_LOCAL_MACHINE\Software\Microsoft\Windows\CurrentVersion\Policies\System" -ValueName "LegalNoticeCaption" -Type String -Value "ATENCAO"
Set-GPRegistryValue -Name $gpoWarn.DisplayName -Key "HKEY_LOCAL_MACHINE\Software\Microsoft\Windows\CurrentVersion\Policies\System" -ValueName "LegalNoticeText" -Type String -Value "Aviso: A utilizacao deste sistema e restrita a pessoas autorizadas. A actividade pode ser monitorizada e registada."

# 5. Redirecionamento de fuso horario
$gpoRDS = New-GPOLink -Name "GPO-RDS-TimeZone" -OU "OU=Utilizadores,OU=PROJETO,DC=PDGL,DC=local"
Set-GPRegistryValue -Name $gpoRDS.DisplayName -Key "HKEY_LOCAL_MACHINE\Software\Policies\Microsoft\Windows NT\Terminal Services" -ValueName "fEnableTimeZoneRedirection" -Type DWord -Value 1

# 6. Script de logon (logon.cmd)
Copy-Item Z:\logon.cmd "C:\Windows\SYSVOL\sysvol\PDGL.local\scripts\logon.cmd" -Force
$gpoLogon = New-GPOLink -Name "GPO-LogonScript" -OU "DC=PDGL,DC=local"
Set-GPRegistryValue -Name $gpoLogon.DisplayName -Key "HKEY_CURRENT_USER\Software\Policies\Microsoft\Windows\System\Scripts\Logon" -ValueName "0" -Type String -Value "logon.cmd"