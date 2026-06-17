<#
.SINOPSE
    Script de monitorizacao basica para o servidor de servicos.
.DESCRICAO
    Verifica os servicos locais (RemoteAccess, sshd, LanmanServer, Schedule),
    recolhe eventos criticos do sistema e espaco em disco.
    Grupo 03 – Elemento 4.
#>

New-Item -Path "C:\Scripts" -ItemType Directory -Force

@'
$Output = "C:\Scripts\Monitor-Report.txt"
Get-Date | Out-File $Output
Get-WinEvent -LogName System -MaxEvents 20 | Where-Object { $_.LevelDisplayName -in @("Error","Critical") } | Format-Table TimeCreated, Id, ProviderName, Message -AutoSize | Out-File $Output -Append
Get-Service RemoteAccess, sshd, LanmanServer, Schedule | Select-Object Name, Status | Out-File $Output -Append
Get-Volume | Select-Object DriveLetter, SizeRemaining, Size | Out-File $Output -Append
Write-Host "Relatorio gerado em $Output"
'@ | Set-Content -Path "C:\Scripts\Monitor-System.ps1"

$action = New-ScheduledTaskAction -Execute "PowerShell.exe" -Argument "-File C:\Scripts\Monitor-System.ps1"
$trigger = New-ScheduledTaskTrigger -Daily -At 09:00
Register-ScheduledTask -TaskName "MonitorDiario" -Action $action -Trigger $trigger -User "SYSTEM"

Write-Host "Monitorizacao configurada." -ForegroundColor Green