#!/bin/bash
# deploy_master.sh - Control Central SSH

echo "Seleccione el entorno de despliegue:"
echo "1) Servidor Linux (Ubuntu)"
echo "2) Servidor Windows (IIS)"
read -p "Opción: " OS_OPT

if [ "$OS_OPT" == "1" ]; then
    echo "Conectando a Linux..."
    scp http_functions.sh main_linux.sh abraham@192.168.100.10:/tmp/
    ssh -t abraham@192.168.100.10 " cd /tmp && chmod +x /tmp/main_linux.sh && sudo /tmp/main_linux.sh"
elif [ "$OS_OPT" == "2" ]; then
    echo "Conectando a Windows..."
    scp http_functions.ps1 main_windows.ps1 Administrador@192.168.100.20:./
    ssh -t Administrador@192.168.100.20 "powershell -ExecutionPolicy Bypass -File .\main_windows.ps1"
else
    echo "Opción no válida."
fi
