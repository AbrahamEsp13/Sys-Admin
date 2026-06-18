# Encapsulamiento: Verificar privilegios de Administrador
function Test-IsAdmin {
    $Identity = [Security.Principal.WindowsIdentity]::GetCurrent()
    $Principal = New-Object Security.Principal.WindowsPrincipal($Identity)
    if (-not $Principal.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Error "[!] Error: Este script requiere ejecutarse como Administrador."
        Exit
    }
}
