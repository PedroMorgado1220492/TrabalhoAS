$OU = "OU=Grupos,OU=PROJETO,DC=PDGL,DC=local"
$groups = @(
    @{Name="Gestores de TI"; Sam="GestoresTI"; Members=@("pedro","dinis","guilherme","leonardo")},
    @{Name="Utilizadores de RD"; Sam="RDS_Users"; Members=@("UserA03","UserB03","UserC03","UserD03","UserE03")},
    @{Name="Utilizadores básicos"; Sam="Basic_Users"; Members=@("UserD03","UserE03")},
    @{Name="VPN Users"; Sam="VPN_Users"; Members=@()}
)

foreach ($g in $groups) {
    $group = Get-ADGroup -Identity $g.Sam -ErrorAction SilentlyContinue
    if (-not $group) {
        $group = New-ADGroup -Name $g.Name -SamAccountName $g.Sam -GroupScope Global -Path $OU
    }
    # Adicionar membros apenas se ainda não pertencerem
    $currentMembers = Get-ADGroupMember -Identity $g.Sam | Select-Object -ExpandProperty SamAccountName
    foreach ($m in $g.Members) {
        if ($currentMembers -notcontains $m) {
            Add-ADGroupMember -Identity $g.Sam -Members $m -ErrorAction SilentlyContinue
        }
    }
}