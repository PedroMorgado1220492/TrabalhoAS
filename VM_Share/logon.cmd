@echo off
rem Sincronizar a hora com o servidor ntp02.oal.ul.pt
w32tm /resync /computer:ntp02.oal.ul.pt

rem Atribuir unidade de rede U:
net use U: \\SRV-APP-03\UserShares$\%USERNAME% /persistent:yes

rem Sincronizar perfil (opcional, roaming profile faz automaticamente)