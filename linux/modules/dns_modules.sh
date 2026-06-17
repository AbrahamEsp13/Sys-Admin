#!/bin/bash

function configurar_dns() {
    echo -e "\n\e[36m--- MÓDULO: SERVIDOR DNS (BIND9) ---\e[0m"
    instalar_paquete "bind9"
    instalar_paquete "bind9utils"
    
    DOMAIN="reprobados.com"
    CURRENT_IP="192.168.100.10"
    read -p "Ingrese la IP a la que apuntará $DOMAIN (Sugerido: 192.168.100.50): " TARGET_IP

    echo "[*] Generando zonas en BIND9..."
    cat << EOF | sudo tee /etc/bind/named.conf.local > /dev/null
zone "$DOMAIN" {
    type master;
    file "/var/cache/bind/db.$DOMAIN";
};
EOF

    cat << EOF | sudo tee /var/cache/bind/db.$DOMAIN > /dev/null
\$TTL    604800
@       IN      SOA     ns1.$DOMAIN. admin.$DOMAIN. (
                     2026061601         ; Serial
                         604800         ; Refresh
                          86400         ; Retry
                        2419200         ; Expire
                         604800 )       ; Negative Cache TTL
@       IN      NS      ns1.$DOMAIN.
ns1     IN      A       $CURRENT_IP
@       IN      A       $TARGET_IP
www     IN      A       $TARGET_IP
EOF

    systemctl restart bind9
    systemctl enable bind9 > /dev/null 2>&1
    echo -e "\e[32m[+] Servicio DNS activo y configurado.\e[0m"
}
