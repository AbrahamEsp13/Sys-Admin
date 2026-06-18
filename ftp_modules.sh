#!/bin/bash

function configurar_ftp() {
    echo -e "\n\e[36m--- MÓDULO: SERVIDOR FTP (VSFTPD) ---\e[0m"
    instalar_paquete "vsftpd"

    echo "[*] Configurando grupos del sistema..."
    getent group reprobados >/dev/null || groupadd reprobados
    getent group recursadores >/dev/null || groupadd recursadores

    echo "[*] Estructurando directorios base y permisos globales..."
    mkdir -p /var/ftp/shared/general
    mkdir -p /var/ftp/shared/reprobados
    mkdir -p /var/ftp/shared/recursadores
    mkdir -p /var/ftp/anon/general

    # Permisos de las carpetas compartidas
    chmod 777 /var/ftp/shared/general
    chown root:reprobados /var/ftp/shared/reprobados
    chmod 770 /var/ftp/shared/reprobados
    chown root:recursadores /var/ftp/shared/recursadores
    chmod 770 /var/ftp/shared/recursadores

    # Enlace para el usuario anónimo (Solo lectura)
    mount --bind /var/ftp/shared/general /var/ftp/anon/general > /dev/null 2>&1
    chmod 555 /var/ftp/anon
    chmod 555 /var/ftp/anon/general

    echo "[*] Generando archivo de configuración /etc/vsftpd.conf..."
    cp /etc/vsftpd.conf /etc/vsftpd.conf.bak
    cat << EOF | sudo tee /etc/vsftpd.conf > /dev/null
listen=NO
listen_ipv6=YES
anonymous_enable=YES
anon_root=/var/ftp/anon
local_enable=YES
write_enable=YES
local_umask=022
dirmessage_enable=YES
use_localtime=YES
xferlog_enable=YES
connect_from_port_20=YES
chroot_local_user=YES
allow_writeable_chroot=YES
secure_chroot_dir=/var/run/vsftpd/empty
pam_service_name=vsftpd
rsa_cert_file=/etc/ssl/certs/ssl-cert-snakeoil.pem
rsa_private_key_file=/etc/ssl/private/ssl-cert-snakeoil.key
ssl_enable=NO
EOF

    systemctl restart vsftpd
    systemctl enable vsftpd > /dev/null 2>&1

    # Lógica de creación masiva de usuarios
    read -p "¿Cuántos usuarios desea crear/gestionar? (n): " NUM_USUARIOS
    
    for (( i=1; i<=NUM_USUARIOS; i++ ))
    do
        echo -e "\n\e[33m--- Configurando Usuario $i ---\e[0m"
        read -p "Nombre de usuario: " FTP_USER
        read -s -p "Contraseña: " FTP_PASS
        echo ""
        read -p "Grupo asignado (reprobados/recursadores): " FTP_GROUP

        # Validar grupo
        if [[ "$FTP_GROUP" != "reprobados" && "$FTP_GROUP" != "recursadores" ]]; then
            echo -e "\e[31m[!] Grupo inválido. Asignando a 'reprobados' por defecto.\e[0m"
            FTP_GROUP="reprobados"
        fi

        # Crear usuario si no existe, o cambiarlo de grupo si ya existe
        if id "$FTP_USER" &>/dev/null; then
            echo "[*] El usuario $FTP_USER ya existe. Actualizando grupo y permisos..."
            usermod -g $FTP_GROUP $FTP_USER
        else
            useradd -g $FTP_GROUP -d /home/$FTP_USER -s /sbin/nologin $FTP_USER
            echo "[*] Usuario creado exitosamente."
        fi
        
        echo "$FTP_USER:$FTP_PASS" | chpasswd

        # Construir la estructura visual requerida en el Home del usuario
        mkdir -p /home/$FTP_USER/general
        mkdir -p /home/$FTP_USER/$FTP_GROUP
        mkdir -p /home/$FTP_USER/$FTP_USER

        chown $FTP_USER:$FTP_GROUP /home/$FTP_USER
        chown $FTP_USER:$FTP_GROUP /home/$FTP_USER/$FTP_USER

        # Montar los accesos directos de lectura/escritura a las carpetas globales
        mount --bind /var/ftp/shared/general /home/$FTP_USER/general > /dev/null 2>&1
        mount --bind /var/ftp/shared/$FTP_GROUP /home/$FTP_USER/$FTP_GROUP > /dev/null 2>&1
        
        echo -e "\e[32m[+] Estructura de directorios generada para $FTP_USER.\e[0m"
    done
    
    echo -e "\n\e[32m[+] Despliegue de vsftpd completado.\e[0m"
}
