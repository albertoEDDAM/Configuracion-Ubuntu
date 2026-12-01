#!/bin/bash

for (( ; ; ))
do
    echo "============================================================"
    echo "       GESTOR DE PERMISOS DE ARCHIVOS Y DIRECTORIOS"
    echo "============================================================"
    echo "1. Consultar permisos de un archivo o directorio"
    echo "2. Modificar permisos (modo octal: ej. 755, 644, 600)"
    echo "3. Modificar permisos (modo simbólico: ej. u+x, g+w, o-r)"
    echo "4. Cambiar propietario y/o grupo (chown)"
    echo "5. Crear archivo o directorio y asignar permisos"
    echo "6. Salir"
    echo "============================================================"
    read -p "Seleccione una opción (1-6): " opcion
    echo ""

    # 1. Consultar permisos
    if [ "$opcion" == "1" ]; then
        read -p "Introduzca la ruta del archivo o directorio: " ruta
        if [ -e "$ruta" ]; then
            echo "--- PERMISOS ACTUALES ---"
            ls -ld "$ruta"
            if [ -d "$ruta" ]; then
                read -p "¿Desea ver también el contenido interno del directorio? (s/n): " ver_int
                if [ "$ver_int" == "s" ] || [ "$ver_int" == "S" ]; then
                    ls -la "$ruta"
                fi
            fi
        else
            echo "[ERROR] La ruta '$ruta' no existe."
        fi

    # 2. Modificar permisos (modo octal)
    elif [ "$opcion" == "2" ]; then
        read -p "Introduzca la ruta del archivo o directorio: " ruta
        if [ -e "$ruta" ]; then
            echo "Permisos actuales:"
            ls -ld "$ruta"
            read -p "Introduzca los nuevos permisos en octal (ej. 644, 755, 700): " modo

            if [ -d "$ruta" ]; then
                read -p "¿Aplicar de forma recursiva a todo su contenido? (s/n): " rec
                if [ "$rec" == "s" ] || [ "$rec" == "S" ]; then
                    sudo chmod -R "$modo" "$ruta"
                else
                    sudo chmod "$modo" "$ruta"
                fi
            else
                sudo chmod "$modo" "$ruta"
            fi

            echo "Permisos actualizados:"
            ls -ld "$ruta"
        else
            echo "[ERROR] La ruta '$ruta' no existe."
        fi

    # 3. Modificar permisos (modo simbólico)
    elif [ "$opcion" == "3" ]; then
        read -p "Introduzca la ruta del archivo o directorio: " ruta
        if [ -e "$ruta" ]; then
            echo "Permisos actuales:"
            ls -ld "$ruta"
            read -p "Introduzca el cambio simbólico (ej. u+x, g+w, o-rwx, a+r): " simb

            if [ -d "$ruta" ]; then
                read -p "¿Aplicar de forma recursiva a todo su contenido? (s/n): " rec
                if [ "$rec" == "s" ] || [ "$rec" == "S" ]; then
                    sudo chmod -R "$simb" "$ruta"
                else
                    sudo chmod "$simb" "$ruta"
                fi
            else
                sudo chmod "$simb" "$ruta"
            fi

            echo "Permisos actualizados:"
            ls -ld "$ruta"
        else
            echo "[ERROR] La ruta '$ruta' no existe."
        fi

    # 4. Cambiar propietario y/o grupo
    elif [ "$opcion" == "4" ]; then
        read -p "Introduzca la ruta del archivo o directorio: " ruta
        if [ -e "$ruta" ]; then
            echo "Propietario y grupo actuales:"
            ls -ld "$ruta"
            read -p "Nuevo propietario (deje vacío si no cambia): " prop
            read -p "Nuevo grupo (deje vacío si no cambia): " grp

            if [ -n "$prop" ] && [ -n "$grp" ]; then
                objetivo="$prop:$grp"
            elif [ -n "$prop" ]; then
                objetivo="$prop"
            elif [ -n "$grp" ]; then
                objetivo=":$grp"
            else
                echo "[ERROR] No se indicó ni propietario ni grupo."
                continue
            fi

            if [ -d "$ruta" ]; then
                read -p "¿Aplicar de forma recursiva a todo su contenido? (s/n): " rec
                if [ "$rec" == "s" ] || [ "$rec" == "S" ]; then
                    sudo chown -R "$objetivo" "$ruta"
                else
                    sudo chown "$objetivo" "$ruta"
                fi
            else
                sudo chown "$objetivo" "$ruta"
            fi

            echo "Resultado actualizado:"
            ls -ld "$ruta"
        else
            echo "[ERROR] La ruta '$ruta' no existe."
        fi

    # 5. Crear archivo o directorio y asignar permisos
    elif [ "$opcion" == "5" ]; then
        echo "  a) Crear archivo"
        echo "  b) Crear directorio"
        read -p "Seleccione tipo (a/b): " tipo
        read -p "Nombre o ruta completa a crear: " nuevo
        read -p "Permisos en octal a asignar (ej. 644 para archivo, 755 para directorio): " modo

        if [ "$tipo" == "a" ] || [ "$tipo" == "A" ]; then
            touch "$nuevo"
            chmod "$modo" "$nuevo"
            echo "Archivo creado:"
            ls -ld "$nuevo"
        elif [ "$tipo" == "b" ] || [ "$tipo" == "B" ]; then
            mkdir -p "$nuevo"
            chmod "$modo" "$nuevo"
            echo "Directorio creado:"
            ls -ld "$nuevo"
        else
            echo "[ERROR] Tipo no válido."
        fi

    # 6. Salir
    elif [ "$opcion" == "6" ]; then
        echo "Saliendo del gestor de permisos..."
        break

    else
        echo "[ERROR] Opción no válida. Seleccione un número del 1 al 6."
    fi
    echo ""
done
