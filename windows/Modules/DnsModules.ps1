function Configurar-Dns {
    Write-Host "`n--- MODULO: SERVIDOR DNS ---" -ForegroundColor Cyan
    $RolDNS = Get-WindowsFeature -Name DNS
    if ($RolDNS.Installed) {
        Write-Host "[IDEMPOTENTE] El rol DNS ya esta instalado." -ForegroundColor Green
    } else {
        Write-Host "[*] Instalando rol DNS de forma desatendida..." -ForegroundColor Yellow
        Install-WindowsFeature -Name DNS -IncludeManagementTools | Out-Null
    }

    $Domain = "reprobados.com"
    $TargetIP = Read-Host "Ingrese la IP a la que apuntara el dominio (Sugerido: 192.168.100.50)"
    
    try {
        Add-DnsServerPrimaryZone -Name $Domain -ZoneFile "$Domain.dns" -ErrorAction Stop | Out-Null
        Add-DnsServerResourceRecordA -ZoneName $Domain -Name "@" -IPv4Address $TargetIP -ErrorAction Stop | Out-Null
        Add-DnsServerResourceRecordA -ZoneName $Domain -Name "www" -IPv4Address $TargetIP -ErrorAction Stop | Out-Null
        Write-Host "[+] Zona $Domain y registros creados exitosamente apuntando a $TargetIP." -ForegroundColor Green
    } catch {
        Write-Host "[!] Aviso: La zona o los registros ya existen." -ForegroundColor Yellow
    }
}
