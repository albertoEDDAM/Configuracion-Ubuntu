#!/bin/bash

# Bucle for infinito para mantener el menú activo sin usar while
for (( ; ; ))
do
    echo "==================================================="
    echo "         GESTOR INTERACTIVO DE FIREWALL UFW"
    echo "==================================================="
    echo "1. Consultar el estado del firewall"
    echo "2. Activar o desactivar UFW"
    echo "3. Configurar políticas predeterminadas (deny in / allow out)"
    echo "4. Permitir o bloquear puertos (TCP/UDP)"
    echo "5. Permitir conexiones desde una dirección IP"
    echo "6. Recargar el firewall"
    echo "7. Salir del programa"
    echo "==================================================="
    read -p "Seleccione una opción (1-7): " opcion
    echo ""

    # 1. Consultar el estado del firewall
    if [ "$opcion" == "1" ]; then
        echo "--- ESTADO ACTUAL DE UFW ---"
        sudo ufw status verbose

    # 2. Activar y desactivar UFW (Operación crítica)
    elif [ "$opcion" == "2" ]; then
        echo "  a) Activar UFW"
        echo "  b) Desactivar UFW"
        read -p "Seleccione una acción (a/b): " accion_ufw

        if [ "$accion_ufw" == "a" ] || [ "$accion_ufw" == "A" ]; then
            read -p "¿Está seguro de que desea ACTIVAR el firewall? (s/n): " confirmar
            if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
                sudo ufw enable
            else
                echo "Operación cancelada."
            fi
        elif [ "$accion_ufw" == "b" ] || [ "$accion_ufw" == "B" ]; then
            read -p "¡ATENCIÓN! ¿Está seguro de que desea DESACTIVAR el firewall? (s/n): " confirmar
            if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
                sudo ufw disable
            else
                echo "Operación cancelada."
            fi
        else
            echo "[ERROR] Subopción no válida."
        fi

    # 3. Configurar políticas predeterminadas (Operación crítica)
    elif [ "$opcion" == "3" ]; then
        echo "Se configurará: DENY en tráfico entrante y ALLOW en tráfico saliente."
        read -p "¿Desea aplicar estas políticas predeterminadas? (s/n): " confirmar
        if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
            sudo ufw default deny incoming
            sudo ufw default allow outgoing
            echo "Políticas predeterminadas aplicadas correctamente."
        else
            echo "Operación cancelada."
        fi

    # 4. Permitir y bloquear puertos (TCP/UDP) con bucle for
    elif [ "$opcion" == "4" ]; then
        echo "  a) Permitir puerto (allow)"
        echo "  b) Bloquear puerto (deny)"
        read -p "Seleccione acción (a/b): " accion_puerto
        read -p "¿Cuántos puertos desea configurar? " num_puertos

        for (( i=1; i<=num_puertos; i++ ))
        do
            echo "--- Puerto $i de $num_puertos ---"
            read -p "Número de puerto (ej. 22, 80, 443): " puerto
            read -p "Protocolo (tcp/udp): " protocolo

            if [ "$accion_puerto" == "a" ] || [ "$accion_puerto" == "A" ]; then
                read -p "¿Confirmar PERMITIR puerto $puerto/$protocolo? (s/n): " confirmar
                if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
                    sudo ufw allow "$puerto/$protocolo"
                else
                    echo "Regla omitida."
                fi
            elif [ "$accion_puerto" == "b" ] || [ "$accion_puerto" == "B" ]; then
                read -p "¿Confirmar BLOQUEAR puerto $puerto/$protocolo? (s/n): " confirmar
                if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
                    sudo ufw deny "$puerto/$protocolo"
                else
                    echo "Regla omitida."
                fi
            else
                echo "[ERROR] Acción no válida."
                break
            fi
        done

    # 5. Permitir conexiones desde una dirección IP
    elif [ "$opcion" == "5" ]; then
        read -p "Introduzca la dirección IP origen a permitir (ej. 192.168.1.50): " ip_origen
        read -p "¿Confirmar PERMITIR todo el tráfico desde $ip_origen? (s/n): " confirmar
        if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
            sudo ufw allow from "$ip_origen"
        else
            echo "Operación cancelada."
        fi

    # 6. Recargar el firewall (Operación crítica)
    elif [ "$opcion" == "6" ]; then
        read -p "¿Está seguro de que desea RECARGAR las reglas de UFW? (s/n): " confirmar
        if [ "$confirmar" == "s" ] || [ "$confirmar" == "S" ]; then
            sudo ufw reload
        else
            echo "Operación cancelada."
        fi

    # 7. Salir del programa
    elif [ "$opcion" == "7" ]; then
        echo "Saliendo del gestor de firewall..."
        break

    else
        echo "[ERROR] Opción no válida. Seleccione un número del 1 al 7."
    fi
    echo ""
done
