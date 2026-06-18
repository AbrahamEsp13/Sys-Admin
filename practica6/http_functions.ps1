# http_functions.ps1 - Módulo de funciones Web en Windows

Function Validar-Puerto {
    param([int]$Puerto)
    if ($Puerto -lt 1024 -and $Puerto -ne 80) { return $false }
    $Ocupado = Get-NetTCPConnection -LocalPort $Puerto -ErrorAction SilentlyContinue
    if ($Ocupado) { return $false }
    return $true
}

Function Instalar-IIS {
    param([int]$Puerto)
    Write-Host "Iniciando instalación forzosa y silenciosa de IIS..."
    Install-WindowsFeature -name Web-Server -IncludeManagementTools -LogPath "$env:temp\iis_install.log" | Out-Null

    # Cambio de puerto (Binding)
    Import-Module WebAdministration
    Remove-WebBinding -Name "Default Web Site" -BindingInformation "*:80:" -ErrorAction SilentlyContinue
    New-WebBinding -Name "Default Web Site" -Protocol http -Port $Puerto -IPAddress "*"

    # Index.html personalizado
    $VersionIIS = (Get-ItemProperty "HKLM:\SOFTWARE\Microsoft\InetStp").VersionString
    $Html = "<h1>Servidor: IIS - Versión: $VersionIIS - Puerto: $Puerto</h1>"
    Set-Content -Path "C:\inetpub\wwwroot\index.html" -Value $Html -Force

    # Permisos NTFS estrictos (Bloqueo del sistema de archivos)
    icacls "C:\inetpub\wwwroot" /grant "IIS_IUSRS:(OI)(CI)(RX)" /T | Out-Null
    icacls "C:\inetpub\wwwroot" /inheritance:r | Out-Null # Romper herencia

    # Hardening: Ocultar X-Powered-By y añadir Security Headers
    Remove-WebConfigurationProperty -pspath 'MACHINE/WEBROOT/APPHOST' -filter "system.webServer/httpProtocol/customHeaders" -name "." -AtElement @{name='X-Powered-By'} -ErrorAction SilentlyContinue
    Add-WebConfigurationProperty -pspath 'MACHINE/WEBROOT/APPHOST' -filter "system.webServer/httpProtocol/customHeaders" -name "." -value @{name='X-Frame-Options';value='SAMEORIGIN'}
    Add-WebConfigurationProperty -pspath 'MACHINE/WEBROOT/APPHOST' -filter "system.webServer/httpProtocol/customHeaders" -name "." -value @{name='X-Content-Type-Options';value='nosniff'}

    # Bloquear métodos TRACE/TRACK vía Request Filtering
    Add-WebConfigurationProperty -pspath 'MACHINE/WEBROOT/APPHOST' -filter "system.webServer/security/requestFiltering/verbs" -name "." -value @{verb='TRACE';allowed='false'}
    Add-WebConfigurationProperty -pspath 'MACHINE/WEBROOT/APPHOST' -filter "system.webServer/security/requestFiltering/verbs" -name "." -value @{verb='TRACK';allowed='false'}

    # Firewall
    New-NetFirewallRule -DisplayName "HTTP-Custom-Port-$Puerto" -Direction Inbound -LocalPort $Puerto -Protocol TCP -Action Allow | Out-Null

    Restart-Service W3SVC
    Write-Host "Despliegue finalizado con éxito."
}
