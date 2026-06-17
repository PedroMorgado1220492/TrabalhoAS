<#
.SINOPSE
    Menu interativo de gestao de Active Directory e servicos relacionados.
.DESCRICAO
    Oferece opcoes para criar utilizadores, eliminar, editar propriedades,
    adicionar ao grupo VPN, listar RemoteApps publicadas e outras tarefas.
    Inclui tratamento de erros e validacao de inputs.
    Grupo 03 – Elemento 2.
#>

# ======================== FUNCOES DE APOIO ========================
function Show-Menu {
    param (
        [string]$Title = 'Gestao de AD'
    )
    Clear-Host
    Write-Host "-------------------------------------------------"
    Write-Host "Active Directory: $Title"
    Write-Host "-------------------------------------------------"
    Write-Host "Indique o que pretende fazer:"
    Write-Host "1. Criar varios utilizadores"
    Write-Host "2. Eliminar um utilizador"
    Write-Host "3. Editar propriedade de um utilizador"
    Write-Host "4. Adicionar utilizador ao grupo VPN"
    Write-Host "5. Listar todas as RemoteApps publicadas"
    Write-Host "6. (Extra) Mostrar membros de um grupo"
    Write-Host "S. Sair"
    Write-Host "-------------------------------------------------"
}

# ======================== FUNCOES PARA CADA OPCAO ========================

function Criar-Users {
    Write-Host "Criacao de utilizadores. Insira os dados ou 'sair' para terminar." -ForegroundColor Cyan
    do {
        $sam = Read-Host "SamAccountName (ex: user123)"
        if ($sam -eq 'sair') { break }
        $name = Read-Host "Nome completo"
        $given = Read-Host "Nome proprio"
        $surname = Read-Host "Apelido"
        $pass = Read-Host "Password" -AsSecureString
        $ou = Read-Host "DN da OU (ex: OU=Utilizadores,OU=PROJETO,DC=PDGL,DC=local)"

        if (-not $sam -or -not $name) {
            Write-Host "Campos obrigatorios em falta. Tente novamente." -ForegroundColor Red
            continue
        }

        try {
            New-ADUser -Name $name -SamAccountName $sam -GivenName $given -Surname $surname `
                       -UserPrincipalName "$sam@PDGL.local" -Path $ou `
                       -AccountPassword $pass -Enabled $true -ChangePasswordAtLogon $true `
                       -ErrorAction Stop
            Write-Host "Utilizador '$sam' criado com sucesso." -ForegroundColor Green
        } catch {
            Write-Host "Erro: $_" -ForegroundColor Red
        }
    } while ($true)
}

function Eliminar-User {
    $sam = Read-Host "SamAccountName do utilizador a eliminar"
    if (-not $sam) { return }
    try {
        $user = Get-ADUser -Identity $sam -ErrorAction Stop
        $conf = Read-Host "Tem a certeza que deseja eliminar $($user.Name) (S/N)?"
        if ($conf -eq 'S') {
            Remove-ADUser -Identity $sam -Confirm:$false
            Write-Host "Utilizador '$sam' removido." -ForegroundColor Green
        } else {
            Write-Host "Operacao cancelada." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Utilizador nao encontrado ou erro: $_" -ForegroundColor Red
    }
}

function Editar-User {
    $sam = Read-Host "SamAccountName do utilizador a modificar"
    if (-not $sam) { return }
    try {
        $user = Get-ADUser -Identity $sam -Properties * -ErrorAction Stop
        Write-Host "Propriedades editaveis (ex: DisplayName, Description, Office, City, Department, Title)" -ForegroundColor Cyan
        $prop = Read-Host "Qual propriedade deseja alterar?"
        $novoValor = Read-Host "Novo valor para $prop"
        Set-ADUser -Identity $sam -Replace @{$prop=$novoValor}
        Write-Host "Propriedade '$prop' atualizada para '$novoValor'." -ForegroundColor Green
    } catch {
        Write-Host "Erro: $_" -ForegroundColor Red
    }
}

function Add-UserVPN {
    $sam = Read-Host "SamAccountName do utilizador"
    if (-not $sam) { return }
    try {
        $user = Get-ADUser -Identity $sam -ErrorAction Stop
        Add-ADGroupMember -Identity "VPN_Users" -Members $sam -ErrorAction Stop
        Write-Host "$sam adicionado ao grupo VPN Users." -ForegroundColor Green
    } catch {
        Write-Host "Erro: $_" -ForegroundColor Red
    }
}

function List-RemoteApps {
    Write-Host "A verificar RemoteApps no servidor de RDS..." -ForegroundColor Cyan
    if (-not (Get-Module -ListAvailable -Name RemoteDesktopServices)) {
        Write-Host "Modulo RDS nao esta disponivel. Execute esta opcao no servidor RDS-SVR-03." -ForegroundColor Red
        return
    }
    try {
        $apps = Get-RDRemoteApp -CollectionName "PDGL-Apps" -ErrorAction Stop
        if ($apps) {
            $apps | Format-Table CollectionName, DisplayName, FilePath
        } else {
            Write-Host "Nenhuma RemoteApp publicada." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Erro ao obter RemoteApps: $_" -ForegroundColor Red
    }
}

function Mostrar-MembrosGrupo {
    $grupo = Read-Host "Nome do grupo (SamAccountName)"
    if (-not $grupo) { return }
    try {
        $membros = Get-ADGroupMember -Identity $grupo -ErrorAction Stop
        if ($membros) {
            Write-Host "Membros do grupo '$grupo':" -ForegroundColor Green
            $membros | Format-Table Name, SamAccountName
        } else {
            Write-Host "O grupo nao tem membros." -ForegroundColor Yellow
        }
    } catch {
        Write-Host "Erro: $_" -ForegroundColor Red
    }
}

# ======================== LOOP PRINCIPAL ========================
do {
    Show-Menu -Title 'Tarefas Administrativas'
    $selection = Read-Host "Por favor indique a sua opcao"

    switch ($selection) {
        '1' { Criar-Users }
        '2' { Eliminar-User }
        '3' { Editar-User }
        '4' { Add-UserVPN }
        '5' { List-RemoteApps }
        '6' { Mostrar-MembrosGrupo }
        's' { return }
        default {
            Write-Host "Opcao invalida." -ForegroundColor Red
        }
    }
    Write-Host "-------------------------------------------------"
    Read-Host "Prima Enter para continuar"
} until ($selection -eq 's')