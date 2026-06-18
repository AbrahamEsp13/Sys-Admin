# Modularizacion: Importacion de bibliotecas (Dot-sourcing)
. .\Modules\Utils.ps1
. .\Modules\DhcpModules.ps1
. .\Modules\DnsModules.ps1

Test-IsAdmin

do {
    Clear-Host
    Write-Host "=======================================================" -ForegroundColor Cyan
    Write-Host "      ORQUESTADOR DE REDES (ARQUITECTURA MODULAR)      " -ForegroundColor Cyan
    Write-Host "=======================================================" -ForegroundColor Cyan
    Write-Host "1. Ejecutar despliegue DHCP"
    Write-Host "2. Ejecutar despliegue DNS"
    Write-Host "3. Salir"
    $Opcion = Read-Host "Seleccione el modulo a ejecutar [1-3]"

    switch ($Opcion) {
        '1' { Configurar-Dhcp ; Pause }
        '2' { Configurar-Dns ; Pause }
        '3' { Write-Host "Saliendo del orquestador..." }
        default { Write-Host "Opcion invalida." ; Start-Sleep -Seconds 1 }
    }
} while ($Opcion -ne '3')
