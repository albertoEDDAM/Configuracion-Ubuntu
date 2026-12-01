#!/bin/bash

for (( ; ; ))
do
    echo "============================================================"
    echo "      GESTOR DE PROPIETARIOS (USUARIO Y GRUPO)"
    echo "============================================================"
    echo "1. Consultar usuario y grupo propietarios de un archivo/directorio"
    echo "2. Cambiar solo el usuario propietario"
    echo "3. Cambiar solo el grupo propietario"
    echo "4. Cambiar usuario y grupo propietarios a la vez"
    echo "5. Salir"
    echo "============================================================"
    read -p "Seleccione una opción (1-5): " opcion
    echo ""

    # 1. Consultar propietario y grupo actuales
    if [ "$opcion" == "1" ]; then
        read -p "Introduzca la ruta del archivo o directorio: " ruta
        if [ -e "$ruta" ]; then
            echo "--- PROPIETARIO Y GRUPO ACTUALES ---"
            ls -ld "$ruta"
        else
            echo "[ERROR] El archivo o directorio '$ruta' no existe."
        fi

    # 2. Cambiar solo el usuario propietario
    elif [ "$opcion" == "2" ]; then
        read -p "Introduzca la ruta del archivo o directorio: " ruta
        if [ -e "$ruta" ]; then
            read -p "Nuevo usuario propietario: " usuario
            if id "$usuario" &>/dev/null; then
                if [ -d "$ruta" ]; then
                    read -p "¿Aplicar de forma recursiva a todo el contenido del directorio? (s/n): " rec
                    if [ "$rec" == "s" ] || [ "$rec" == "S" ]; then
                        sudo chown -R "$usuario" "$ruta"
                    else
                        sudo chown "$usuario" "$ruta"
                    fi
                else
                    sudo chown "$usuario" "$ruta"
                fi
                echo "Propietario actualizado:"
                ls -ld "$ruta"
            else
                echo "[ERROR] El usuario '$usuario' no existe en el sistema."
            fi
        else
            echo "[ERROR] La ruta '$ruta' no existe."
        fi

    # 3. Cambiar solo el grupo propietario
    elif [ "$opcion" == "3" ]; then
        read -p "Introduzca la ruta del archivo o directorio: " ruta
        if [ -e "$ruta" ]; then
            read -p "Nuevo grupo propietario: " grupo
            if getent group "$grupo" &>/dev/null; then
                if [ -d "$ruta" ]; then
                    read -p "¿Aplicar de forma recursiva a todo el contenido del directorio? (s/n): " rec
                    if [ "$rec" == "s" ] || [ "$rec" == "S" ]; then
                        sudo chgrp -R "$grupo" "$ruta"
                    else
                        sudo chgrp "$grupo" "$ruta"
                    fi
                else
                    sudo chgrp "$grupo" "$ruta"
                fi
                echo "Grupo actualizado:"
                ls -ld "$ruta"
            else
                echo "[ERROR] El grupo '$grupo' no existe en el sistema."
            fi
        else
            echo "[ERROR] La ruta '$ruta' no existe."
        fi

    # 4. Cambiar usuario y grupo propietarios a la vez
    elif [ "$opcion" == "4" ]; then
        read -p "Introduzca la ruta del archivo o directorio: " ruta
        if [ -e "$ruta" ]; then
            read -p "Nuevo usuario propietario: " usuario
            read -p "Nuevo grupo propietario: " grupo

            if ! id "$usuario" &>/dev/null; then
                echo "[ERROR] El usuario '$usuario' no existe en el sistema."
            elif ! getent group "$grupo" &>/dev/null; then
                echo "[ERROR] El grupo '$grupo' no existe en el sistema."
            else
                if [ -d "$ruta" ]; then
                    read -p "¿Aplicar de forma recursiva a todo el contenido del directorio? (s/n): " rec
                    if [ "$rec" == "s" ] || [ "$rec" == "S" ]; then
                        sudo chown -R "$usuario:$grupo" "$ruta"
                    else
                        sudo chown "$usuario:$grupo" "$ruta"
                    fi
                else
                    sudo chown "$usuario:$grupo" "$ruta"
                fi
                echo "Usuario y grupo actualizados:"
                ls -ld "$ruta"
            fi
        else
            echo "[ERROR] La ruta '$ruta' no existe."
        fi

    # 5. Salir
    elif [ "$opcion" == "5" ]; then
        echo "Saliendo del gestor de propietarios..."
        break

    else
        echo "[ERROR] Opción no válida. Seleccione un número del 1 al 5."
    fi
    echo ""
done
