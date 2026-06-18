#!/bin/bash
# http_functions.sh - Módulo de funciones para aprovisionamiento Web en Linux

# Validación de puerto ocupado y reservado
validar_puerto() {
    local puerto=$1
    if [[ ! $puerto =~ ^[0-9]+$ ]] || [ "$puerto" -lt 1024 ] || [ "$puerto" -gt 65535 ] && [ "$puerto" -ne 80 ]; then
        echo "Error: Puerto inválido o reservado por el sistema."
        return 1
    fi
    if ss -tuln | grep -q ":$puerto "; then
        echo "Error: El puerto $puerto ya está ocupado."
        return 1
    fi
    return 0
}

# Consulta dinámica de versiones en los repositorios
obtener_versiones_apache() {
    echo "Consultando versiones disponibles de Apache2..." >&2
    # Extrae las versiones reales del repo (LTS/Latest)
    apt-cache madison apache2 | awk '{print $3}' | head -n 3
}

# Despliegue silencioso y fortificación
instalar_apache() {
    local version=$1
    local puerto=$2

    echo "Iniciando instalación silenciosa de Apache2 versión $version..."
    export DEBIAN_FRONTEND=noninteractive
    apt-get install -y --allow-downgrades apache2="$version"

    # Cambio de puerto
    sed -i "s/Listen 80/Listen $puerto/g" /etc/apache2/ports.conf
    sed -i "s/<VirtualHost \*:80>/<VirtualHost \*:$puerto>/g" /etc/apache2/sites-available/000-default.conf

    # Creación de index.html
    echo "<h1>Servidor: Apache2 - Versión: $version - Puerto: $puerto</h1>" > /var/www/html/index.html

    # Permisos estrictos y usuario dedicado
    chown -R www-data:www-data /var/www/html
    chmod -R 750 /var/www/html

    # Fortificación (Hardening) de Headers
    a2enmod headers > /dev/null 2>&1
    sed -i 's/ServerTokens OS/ServerTokens Prod/g' /etc/apache2/conf-available/security.conf
    sed -i 's/ServerSignature On/ServerSignature Off/g' /etc/apache2/conf-available/security.conf
    
    # Prevenir TRACE y Clickjacking
    echo "TraceEnable off" >> /etc/apache2/apache2.conf
    echo 'Header always set X-Frame-Options "SAMEORIGIN"' >> /etc/apache2/apache2.conf
    echo 'Header always set X-Content-Type-Options "nosniff"' >> /etc/apache2/apache2.conf

    # Firewall
    ufw allow "$puerto"/tcp > /dev/null 2>&1
    if [ "$puerto" -ne 80 ]; then
        ufw deny 80/tcp > /dev/null 2>&1
    fi

    systemctl restart apache2
    echo "Despliegue finalizado con éxito."
}
