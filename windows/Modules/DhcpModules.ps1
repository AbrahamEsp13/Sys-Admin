function Configurar-Dhcp {
    Write-Host "`n--- MODULO: SERVIDOR DHCP ---" -ForegroundColor Cyan
    $RolDHCP = Get-WindowsFeature -Name DHCP
    if ($RolDHCP.Installed) {
        Write-Host "[IDEMPOTENTE] El rol DHCP ya esta instalado." -ForegroundColor Green
    } else {
        Write-Host "[*] Instalando rol DHCP de forma desatendida..." -ForegroundColor Yellow
        Install-WindowsFeature -Name DHCP -IncludeManagementTools | Out-Null
    }
    
    $ScopeName = Read-Host "Ingrese el nombre del ambito (ej. Aula20)"
    $StartIP = Read-Host "Ingrese la IP inicial (ej. 192.168.100.50)"
    $EndIP = Read-Host "Ingrese la IP final (ej. 192.168.100.150)"
    
    try {
        Add-DhcpServerv4Scope -Name $ScopeName -StartRange $StartIP -EndRange $EndIP -SubnetMask 255.255.255.0 -ErrorAction Stop | Out-Null
        Write-Host "[+] Ambito $ScopeName creado exitosamente." -ForegroundColor Green
    } catch {
        Write-Host "[!] Aviso: El ambito ya existe o los parametros chocan." -ForegroundColor Yellow
    }
}
