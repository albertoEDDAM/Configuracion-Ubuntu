#!/bin/bash

while true; do
    echo "==================================================="
    echo "   GESTOR DE CONTRASEÑAS Y POLÍTICAS DE CADUCIDAD"
    echo "==================================================="
    echo "1. Generar contraseñas aleatorias (OpenSSL)"
    echo "2. Cambiar contraseña de un usuario"
    echo "3. Bloquear contraseña de un usuario"
    echo "4. Desbloquear contraseña de un usuario"
    echo "5. Consultar estado de la contraseña"
    echo "6. Consultar políticas de caducidad"
    echo "7. Modificar políticas de caducidad"
    echo "8. Salir"
    echo "==================================================="
    read -p "Seleccione una opción: " opcion
    echo ""

    if [ "$opcion" == "1" ]; then
        read -p "¿Cuántas contraseñas desea generar? " num_pass
        read -p "¿Qué formato desea? (1: Hexadecimal, 2: Base64): " formato
        read -p "Introduzca la longitud en bytes (ej. 14): " longitud
        
        echo "--- RESULTADO ---"
        # Bucle for para generar múltiples contraseñas
        for (( i=1; i<=num_pass; i++ )); do
            if [ "$formato" == "1" ]; then
                openssl rand -hex "$longitud"
            elif [ "$formato" == "2" ]; then
                openssl rand -base64 "$longitud"
            else
                echo "[ERROR] Formato no válido."
                break
            fi
        done

    elif [ "$opcion" == "2" ]; then
        read -p "Nombre del usuario: " usuario
        # Comprobación de existencia del usuario descartando la salida en pantalla
        if id "$usuario" &>/dev/null; then
            sudo passwd "$usuario"
        else
            echo "[ERROR] El usuario '$usuario' no existe en el sistema."
        fi

    elif [ "$opcion" == "3" ]; then
        read -p "Nombre del usuario a bloquear: " usuario
        if id "$usuario" &>/dev/null; then
            sudo passwd -l "$usuario"
            echo "Contraseña de '$usuario' bloqueada correctamente."
        else
            echo "[ERROR] El usuario '$usuario' no existe en el sistema."
        fi

    elif [ "$opcion" == "4" ]; then
        read -p "Nombre del usuario a desbloquear: " usuario
        if id "$usuario" &>/dev/null; then
            sudo passwd -u "$usuario"
            echo "Contraseña de '$usuario' desbloqueada correctamente."
        else
            echo "[ERROR] El usuario '$usuario' no existe en el sistema."
        fi

    elif [ "$opcion" == "5" ]; then
        read -p "Nombre del usuario a consultar: " usuario
        if id "$usuario" &>/dev/null; then
            sudo passwd -S "$usuario"
        else
            echo "[ERROR] El usuario '$usuario' no existe en el sistema."
        fi

    elif [ "$opcion" == "6" ]; then
        read -p "Nombre del usuario a consultar: " usuario
        if id "$usuario" &>/dev/null; then
            sudo chage -l "$usuario"
        else
            echo "[ERROR] El usuario '$usuario' no existe en el sistema."
        fi

    elif [ "$opcion" == "7" ]; then
        read -p "Nombre del usuario: " usuario
        if id "$usuario" &>/dev/null; then
            echo "  a) Forzar cambio de contraseña en el próximo inicio de sesión"
            echo "  b) Establecer días máximos de validez de la contraseña"
            read -p "  Elija una subopción (a/b): " subopcion
            
            if [ "$subopcion" == "a" ]; then
                # Al establecer el último cambio a 0, caduca inmediatamente
                sudo chage -d 0 "$usuario"
                echo "Se forzará a '$usuario' a cambiar su clave al iniciar sesión."
            elif [ "$subopcion" == "b" ]; then
                read -p "  Días de validez máxima: " dias
                sudo chage -M "$dias" "$usuario"
                echo "La contraseña de '$usuario' caducará en $dias días."
            else
                echo "[ERROR] Subopción no válida."
            fi
        else
            echo "[ERROR] El usuario '$usuario' no existe en el sistema."
        fi

    elif [ "$opcion" == "8" ]; then
        echo "Saliendo del administrador de contraseñas..."
        break

    else
        echo "[ERROR] Opción no válida. Elija un número del 1 al 8."
    fi
    echo ""
done
