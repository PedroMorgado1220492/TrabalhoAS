$users = @("pedro","dinis","guilherme","leonardo","UserA03","UserB03","UserC03","UserD03","UserE03")
New-Item -Path "C:\Profiles","C:\UserShares" -ItemType Directory -Force
foreach ($u in $users) { New-Item -Path "C:\Profiles\$u","C:\UserShares\$u" -ItemType Directory -Force }

Remove-SmbShare -Name "Profiles$" -Force -ErrorAction SilentlyContinue
Remove-SmbShare -Name "UserShares$" -Force -ErrorAction SilentlyContinue
New-SmbShare -Name "Profiles$" -Path "C:\Profiles" -FullAccess "PDGL\Domain Admins"
New-SmbShare -Name "UserShares$" -Path "C:\UserShares" -FullAccess "PDGL\Domain Admins"

Grant-SmbShareAccess -Name "UserShares$" -AccountName "PDGL\Domain Users" -AccessRight Change -Force
foreach ($u in $users) {
    $acl = Get-Acl "C:\UserShares\$u"
    $acl.SetAccessRule((New-Object System.Security.AccessControl.FileSystemAccessRule("PDGL\$u", "Modify", "ContainerInherit,ObjectInherit", "None", "Allow")))
    Set-Acl "C:\UserShares\$u" $acl
}