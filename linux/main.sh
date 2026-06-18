#!/bin/bash

# Modularización: Importación de bibliotecas locales
source ./linux/modules/utils.sh
source ./linux/modules/dhcp_modules.sh
source ./linux/modules/dns_modules.sh
source ./linux/modules/ftp_modules.sh

verificar_root

while true; do
    clear
    echo -e "\e[36m=======================================================\e[0m"
    echo -e "\e[36m      ORQUESTADOR DE REDES (ARQUITECTURA MODULAR)      \e[0m"
    echo -e "\e[36m=======================================================\e[0m"
    echo "1. Ejecutar despliegue DHCP"
    echo "2. Ejecutar despliegue DNS"
    echo "3. Salir"
    read -p "Seleccione el módulo a ejecutar [1-3]: " OPCION

    case $OPCION in
        1) configurar_dhcp; read -p "Presione Enter para volver al menú..." ;;
        2) configurar_dns; read -p "Presione Enter para volver al menú..." ;;
        3) echo "Saliendo del orquestador."; exit 0 ;;
        *) echo "Opción inválida."; sleep 1 ;;
    esac
done
