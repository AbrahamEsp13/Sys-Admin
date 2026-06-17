#!/bin/bash

function configurar_dhcp() {
    echo -e "\n\e[36m--- MÓDULO: SERVIDOR DHCP ---\e[0m"
    instalar_paquete "isc-dhcp-server"

    read -p "Ingrese la IP inicial del rango (ej. 192.168.100.50): " ip_inicio
    read -p "Ingrese la IP final del rango (ej. 192.168.100.150): " ip_fin
    read -p "Ingrese la IP del Gateway (ej. 192.168.100.1): " gateway
    read -p "Ingrese la IP del servidor DNS (ej. 192.168.100.10): " dns_ip

    echo "[*] Escribiendo configuración en /etc/dhcp/dhcpd.conf..."
    cat << EOF | sudo tee /etc/dhcp/dhcpd.conf > /dev/null
default-lease-time 600;
max-lease-time 7200;
authoritative;
subnet 192.168.100.0 netmask 255.255.255.0 {
    range $ip_inicio $ip_fin;
    option routers $gateway;
    option domain-name-servers $dns_ip;
}
EOF
    
    echo "[*] Reiniciando servicio..."
    systemctl restart isc-dhcp-server
    systemctl enable isc-dhcp-server > /dev/null 2>&1
    echo -e "\e[32m[+] Servicio DHCP activo y configurado.\e[0m"
}
