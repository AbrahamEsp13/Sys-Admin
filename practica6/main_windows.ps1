# main_windows.ps1 - Orquestador Windows
. .\http_functions.ps1

Write-Host "=== Aprovisionamiento Web Automatizado (Windows) ==="
$InputPort = Read-Host "Ingrese el puerto de escucha deseado (ej. 8080)"
$Puerto = [int]$InputPort

if (Validar-Puerto -Puerto $Puerto) {
    # IIS es mandatorio por rúbrica, pasamos a instalación directa
    Instalar-IIS -Puerto $Puerto
} else {
    Write-Host "Error: Puerto inválido o ya en uso." -ForegroundColor Red
}
