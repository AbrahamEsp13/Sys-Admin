#!/bin/bash
# main_linux.sh - Orquestador Linux
source ./http_functions.sh

echo "=== Aprovisionamiento Web Automatizado (Linux) ==="
read -p "Ingrese el puerto de escucha deseado (ej. 8080): " PUERTO

if validar_puerto "$PUERTO"; then
    echo "Versiones disponibles:"
    versiones=($(obtener_versiones_apache))
    
    for i in "${!versiones[@]}"; do
        echo "$((i+1))) ${versiones[$i]}"
    done
    
    read -p "Seleccione el número de la versión: " OPCION
    idx=$((OPCION-1))
    
    if [ -n "${versiones[$idx]}" ]; then
        instalar_apache "${versiones[$idx]}" "$PUERTO"
    else
        echo "Selección inválida."
    fi
fi
