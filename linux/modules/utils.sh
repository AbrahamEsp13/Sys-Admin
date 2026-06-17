#!/bin/bash

# Encapsulamiento: Función para verificar permisos de superusuario
function verificar_root() {
    if [ "$EUID" -ne 0 ]; then
        echo -e "\e[31m[!] Error: Este script debe ejecutarse con sudo.\e[0m"
        exit 1
    fi
}

# Encapsulamiento: Instalación idempotente de paquetes
function instalar_paquete() {
    local paquete=$1
    if dpkg -l | grep -q "$paquete"; then
        echo -e "\e[32m[IDEMPOTENTE] El paquete $paquete ya está instalado.\e[0m"
    else
        echo -e "\e[33m[*] Instalando $paquete de forma desatendida...\e[0m"
        DEBIAN_FRONTEND=noninteractive apt-get install -y "$paquete" > /dev/null
    fi
}
