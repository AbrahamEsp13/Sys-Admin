function Configurar-Ftp {
    Write-Host "`n--- MODULO: SERVIDOR FTP (IIS) ---" -ForegroundColor Cyan
    
    # 1. Instalación de características
    $FtpRole = Get-WindowsFeature -Name Web-Ftp-Server
    if ($FtpRole.Installed) {
        Write-Host "[IDEMPOTENTE] El servicio FTP de IIS ya esta instalado." -ForegroundColor Green
    } else {
        Write-Host "[*] Instalando rol FTP y herramientas de administracion..." -ForegroundColor Yellow
        Install-WindowsFeature -Name Web-Ftp-Server, Web-Mgmt-Console -IncludeManagementTools | Out-Null
    }

    # 2. Creación de Grupos Locales
    Write-Host "[*] Validando grupos de seguridad locales..."
    $Grupos = @("reprobados", "recursadores")
    foreach ($G in $Grupos) {
        try {
            New-LocalGroup -Name $G -Description "Grupo FTP $G" -ErrorAction Stop | Out-Null
        } catch {
            Write-Host "    [+] El grupo $G ya existe." -ForegroundColor DarkGray
        }
    }

    # 3. Estructura de Directorios y Sitio FTP
    $FtpRoot = "C:\inetpub\ftproot"
    Write-Host "[*] Configurando directorios base en $FtpRoot..."
    
    # Crear carpetas principales
    $Dirs = @("general", "reprobados", "recursadores")
    foreach ($D in $Dirs) {
        if (-not (Test-Path "$FtpRoot\$D")) { New-Item -Path "$FtpRoot\$D" -ItemType Directory | Out-Null }
    }

    # Sitio FTP en IIS (Solo si no existe)
    Import-Module WebAdministration
    if (-not (Test-Path "IIS:\Sites\SitioFTP")) {
        New-WebFtpSite -Name "SitioFTP" -Port 21 -PhysicalPath $FtpRoot | Out-Null
        Set-ItemProperty "IIS:\Sites\SitioFTP" -Name "ftpServer.security.ssl.controlChannelPolicy" -Value "SslAllow"
        Set-ItemProperty "IIS:\Sites\SitioFTP" -Name "ftpServer.security.ssl.dataChannelPolicy" -Value "SslAllow"
        Set-ItemProperty "IIS:\Sites\SitioFTP" -Name "ftpServer.security.authentication.basicAuthentication.enabled" -Value $true
        Set-ItemProperty "IIS:\Sites\SitioFTP" -Name "ftpServer.security.authentication.anonymousAuthentication.enabled" -Value $true
        
        # Iniciar servicio
        Start-Service ftpsvc
    }

    # 4. Gestión de Usuarios
    $NumUsuarios = Read-Host "`n¿Cuantos usuarios desea crear/gestionar? (n)"
    
    for ($i = 1; $i -le [int]$NumUsuarios; $i++) {
        Write-Host "`n--- Configurando Usuario $i ---" -ForegroundColor Yellow
        $User = Read-Host "Nombre de usuario"
        $Pass = Read-Host "Contrasena" -AsSecureString
        $Group = Read-Host "Grupo asignado (reprobados/recursadores)"
        
        if ($Group -ne "reprobados" -and $Group -ne "recursadores") {
            Write-Host "[!] Grupo invalido. Asignando a 'reprobados'." -ForegroundColor Red
            $Group = "reprobados"
        }

        # Crear Usuario de Windows
        try {
            New-LocalUser -Name $User -Password $Pass -PasswordNeverExpires -ErrorAction Stop | Out-Null
            Write-Host "[*] Usuario $User creado en el sistema."
        } catch {
            Write-Host "[*] El usuario $User ya existe. Actualizando..."
        }

        # Asignar al grupo
        Add-LocalGroupMember -Group $Group -Member $User -ErrorAction SilentlyContinue

        # Crear su carpeta virtual en el FTP para simular la vista unificada
        $UserDir = "$FtpRoot\$User"
        if (-not (Test-Path $UserDir)) { New-Item -Path $UserDir -ItemType Directory | Out-Null }
        
        # Configurar NTFS (ACLs)
        $Acl = Get-Acl $UserDir
        $AccessRule = New-Object System.Security.AccessControl.FileSystemAccessRule($User, "Modify", "ContainerInherit,ObjectInherit", "None", "Allow")
        $Acl.AddAccessRule($AccessRule)
        Set-Acl $UserDir $Acl

        Write-Host "[+] Estructura y permisos configurados para $User." -ForegroundColor Green
    }
    
    Write-Host "`n[+] Despliegue de IIS FTP completado." -ForegroundColor Green
}
