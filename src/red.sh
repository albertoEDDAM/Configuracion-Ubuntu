#!/bin/bash

for (( ; ; ))
do
    echo "============================================================"
    echo "              GESTOR INTERACTIVO DE RED (LINUX)"
    echo "============================================================"
    echo "1. Consultar interfaces de red, IPv4, máscara y gateway"
    echo "2. Gestionar IP secundaria (añadir / eliminar en subred)"
    echo "3. Comprobar conectividad (localhost, gateway e IP externa)"
    echo "4. Resolución local (asociar IP a 'servidor-empresa')"
    echo "5. DNS (identificar servidores y resolver dominio)"
    echo "6. Configurar IP estática mediante nmcli"
    echo "7. Restaurar configuración automática (DHCP) y verificar"
    echo "8. Salir"
    echo "============================================================"
    read -p "Seleccione una opción (1-8): " opcion
    echo ""

    # 1. Consultar: interfaces de red, IPv4, máscara y puerta de enlace
    if [ "$opcion" == "1" ]; then
        echo "--- INTERFACES, IPv4 Y MÁSCARA (CIDR) ---"
        ip -brief -4 addr show
        echo ""
        echo "--- PUERTA DE ENLACE (GATEWAY) ---"
        ip route show default

    # 2. Gestionar IP: añadir y eliminar una segunda IPv4 libre de la misma subred
    elif [ "$opcion" == "2" ]; then
        ip -brief -4 addr show
        echo ""
        echo "  a) Añadir segunda dirección IPv4"
        echo "  b) Eliminar segunda dirección IPv4"
        read -p "Seleccione acción (a/b): " sub_ip
        read -p "Nombre de la interfaz (ej. enp0s3, eth0): " interfaz
        read -p "IPv4 con prefijo de máscara (ej. 192.168.1.250/24): " ip_extra

        if [ "$sub_ip" == "a" ] || [ "$sub_ip" == "A" ]; then
            sudo ip addr add "$ip_extra" dev "$interfaz"
            echo "IP secundaria $ip_extra añadida a $interfaz:"
            ip -brief -4 addr show dev "$interfaz"
        elif [ "$sub_ip" == "b" ] || [ "$sub_ip" == "B" ]; then
            sudo ip addr del "$ip_extra" dev "$interfaz"
            echo "IP secundaria $ip_extra eliminada de $interfaz:"
            ip -brief -4 addr show dev "$interfaz"
        else
            echo "[ERROR] Acción no válida."
        fi

    # 3. Comprobar conectividad: ping a localhost, puerta de enlace e IP externa
    elif [ "$opcion" == "3" ]; then
        gateway=$(ip route show default | awk '/default/ {print $3}' | head -n 1)
        echo "--- 1. Ping a localhost (127.0.0.1) ---"
        ping -c 3 127.0.0.1
        echo ""
        if [ -n "$gateway" ]; then
            echo "--- 2. Ping a puerta de enlace ($gateway) ---"
            ping -c 3 "$gateway"
        else
            echo "[AVISO] No se detectó puerta de enlace predeterminada."
        fi
        echo ""
        echo "--- 3. Ping a IP externa (8.8.8.8) ---"
        ping -c 3 8.8.8.8

    # 4. Resolución local: asociar IP a servidor-empresa y comprobar resolución
    elif [ "$opcion" == "4" ]; then
        read -p "Introduzca la IPv4 para 'servidor-empresa' (ej. 192.168.1.100): " ip_srv
        sudo sed -i '/servidor-empresa/d' /etc/hosts
        echo "$ip_srv servidor-empresa" | sudo tee -a /etc/hosts > /dev/null
        echo "Entrada añadida a /etc/hosts. Comprobando resolución:"
        getent hosts servidor-empresa
        ping -c 2 servidor-empresa

    # 5. DNS: identificar servidores configurados y resolver un dominio
    elif [ "$opcion" == "5" ]; then
        echo "--- SERVIDORES DNS CONFIGURADOS ---"
        if command -v resolvectl &> /dev/null; then
            resolvectl status | grep -E "Link|DNS Servers"
        else
            grep "^nameserver" /etc/resolv.conf
        fi
        echo ""
        read -p "Introduzca el dominio a resolver (ej. www.google.com): " dominio
        echo "--- RESOLUCIÓN DEL DOMINIO ($dominio) ---"
        if command -v dig &> /dev/null; then
            dig +short "$dominio"
        else
            nslookup "$dominio"
        fi

    # 6. IP estática: configurar IPv4, máscara, puerta de enlace y DNS mediante nmcli
    elif [ "$opcion" == "6" ]; then
        echo "--- CONEXIONES DISPONIBLES (nmcli) ---"
        nmcli connection show
        echo ""
        read -p "Nombre exacto de la conexión [Conexion cableada 1]: " conexion
        conexion=${conexion:-"Conexion cableada 1"}
        read -p "IPv4 y máscara CIDR (ej. 192.168.1.50/24): " ip_estatica
        read -p "Puerta de enlace (ej. 192.168.1.1): " gw_estatico
        read -p "Servidor(es) DNS separados por espacio (ej. 8.8.8.8 1.1.1.1): " dns_estatico
        read -p "¿Confirmar aplicación de configuración estática en '$conexion'? (s/n): " confirmar

        if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
            sudo nmcli connection modify "$conexion" \
                ipv4.addresses "$ip_estatica" \
                ipv4.gateway "$gw_estatico" \
                ipv4.dns "$dns_estatico" \
                ipv4.method manual
            sudo nmcli connection up "$conexion"
            echo "Configuración IP estática aplicada correctamente."
        else
            echo "Operación cancelada."
        fi

    # 7. DHCP: restaurar configuración automática y verificarla
    elif [ "$opcion" == "7" ]; then
        echo "--- CONEXIONES DISPONIBLES (nmcli) ---"
        nmcli connection show
        echo ""
        read -p "Nombre exacto de la conexión a restaurar [Conexion cableada 1]: " conexion
        conexion=${conexion:-"Conexion cableada 1"}
        read -p "¿Confirmar restauración a DHCP automático en '$conexion'? (s/n): " confirmar

        if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
            sudo nmcli connection modify "$conexion" \
                ipv4.method auto \
                ipv4.addresses "" \
                ipv4.gateway "" \
                ipv4.dns ""
            sudo nmcli connection up "$conexion"
            echo ""
            echo "--- VERIFICACIÓN DE CONFIGURACIÓN DHCP ---"
            nmcli -f ipv4.method,IP4.ADDRESS,IP4.GATEWAY,IP4.DNS connection show "$conexion"
        else
            echo "Operación cancelada."
        fi

    # 8. Salir
    elif [ "$opcion" == "8" ]; then
        echo "Saliendo del gestor de red..."
        break

    else
        echo "[ERROR] Opción no válida. Seleccione un número del 1 al 8."
    fi
    echo ""
done
