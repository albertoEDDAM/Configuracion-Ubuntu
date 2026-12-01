#!/bin/bash

for (( ; ; ))
do
    echo "========================================="
    echo "   ADMINISTRACIÓN DE USUARIOS Y GRUPOS"
    echo "========================================="
    echo "1. Crear usuarios"
    echo "2. Eliminar usuarios"
    echo "3. Crear grupos"
    echo "4. Añadir un usuario a un grupo"
    echo "5. Eliminar un usuario de un grupo"
    echo "6. Consultar un usuario"
    echo "7. Listar usuarios y grupos"
    echo "8. Salir"
    echo "========================================="
    read -p "Seleccione una opción: " opcion

    if [ "$opcion" == "1" ]; then
        read -p "¿Cuántos usuarios desea crear? " num_usr
        for (( i=1; i<=num_usr; i++ )); do
            read -p "Nombre del usuario $i: " nombre_usr
            sudo useradd -m "$nombre_usr"
            echo "Usuario '$nombre_usr' creado correctamente."
        done

    elif [ "$opcion" == "2" ]; then
        read -p "Introduzca el nombre del usuario a eliminar: " nombre_usr
        read -p "¿Desea eliminar también su directorio personal? (s/n): " borrar_dir
        if [ "$borrar_dir" == "s" ] || [ "$borrar_dir" == "S" ]; then
            sudo userdel -r "$nombre_usr"
            echo "Usuario '$nombre_usr' y su directorio personal eliminados."
        else
            sudo userdel "$nombre_usr"
            echo "Usuario '$nombre_usr' eliminado (directorio conservado)."
        fi

    elif [ "$opcion" == "3" ]; then
        read -p "¿Cuántos grupos desea crear? " num_grp
        for (( i=1; i<=num_grp; i++ )); do
            read -p "Nombre del grupo $i: " nombre_grp
            sudo groupadd "$nombre_grp"
            echo "Grupo '$nombre_grp' creado correctamente."
        done

    elif [ "$opcion" == "4" ]; then
        read -p "Nombre del usuario: " nombre_usr
        read -p "Nombre del grupo: " nombre_grp
        sudo usermod -aG "$nombre_grp" "$nombre_usr"
        echo "Usuario '$nombre_usr' añadido al grupo '$nombre_grp'."

    elif [ "$opcion" == "5" ]; then
        read -p "Nombre del usuario: " nombre_usr
        read -p "Nombre del grupo: " nombre_grp
        sudo gpasswd -d "$nombre_usr" "$nombre_grp"
        echo "Usuario '$nombre_usr' eliminado del grupo '$nombre_grp'."

    elif [ "$opcion" == "6" ]; then
        read -p "Nombre del usuario a consultar: " nombre_usr
        id "$nombre_usr"

    elif [ "$opcion" == "7" ]; then
        echo "--- USUARIOS DEL SISTEMA ---"
        awk -F':' '$3 >= 1000 && $3 != 65534 {print $1}' /etc/passwd
        echo ""
        echo "--- GRUPOS DEL SISTEMA ---"
        awk -F':' '$3 >= 1000 && $3 != 65534 {print $1}' /etc/group

    elif [ "$opcion" == "8" ]; then
        echo "Saliendo de la administración..."
        break

    else
        echo "Opción no válida. Por favor, seleccione un número del 1 al 8."
    fi
    echo ""
done
