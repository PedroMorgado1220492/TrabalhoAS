$feat = Install-WindowsFeature -Name RemoteAccess, Routing, DirectAccess-VPN -IncludeManagementTools
if ($feat.RestartNeeded -eq "Yes") { Restart-Computer -Force; exit }
Import-Module RemoteAccess
Install-RemoteAccess -VpnType Vpn -IPAddressRange "192.168.100.220","192.168.100.230" -PassThru
Set-VpnAuthProtocol -UserAuthProtocolAccepted MsChapv2
Set-VpnServerConfiguration -TunnelType Pptp -MaxSessions 4
Set-VpnServerConfiguration -TunnelType L2tp -MaxSessions 4
Set-VpnServerConfiguration -TunnelType Sstp -MaxSessions 4
New-NetFirewallRule -Name "PPTP" -Enabled True -Direction Inbound -Protocol TCP -LocalPort 1723 -Action Allow
New-NetFirewallRule -Name "L2TP-500" -Enabled True -Direction Inbound -Protocol UDP -LocalPort 500 -Action Allow
New-NetFirewallRule -Name "L2TP-4500" -Enabled True -Direction Inbound -Protocol UDP -LocalPort 4500 -Action Allow