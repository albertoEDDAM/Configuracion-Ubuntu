# Administración de sistemas Ubuntu mediante Bash

Documentación técnica y guía de aprendizaje — Implantación de Sistemas Operativos, 1.º ASIR.

## 1. Objetivo y estructura del proyecto

El proyecto reúne seis scripts independientes que ofrecen menús interactivos para administrar usuarios, grupos, contraseñas, permisos, propietarios, firewall y red. No existe un menú central en los archivos entregados: cada script se ejecuta por separado. Los cambios se realizan sobre el sistema operativo real en el que se ejecutan.

| Archivo | Función | Opciones |
|---|---|---:|
| `administracion(2).sh` | Usuarios y grupos | 8 |
| `contraseñas.sh` | Contraseñas y caducidad | 8 |
| `permisos.sh` | Permisos y propiedad | 6 |
| `propietarios.sh` | Usuario y grupo propietarios | 5 |
| `firewall.sh` | Firewall UFW | 7 |
| `red.sh` | Configuración y diagnóstico de red | 8 |

## 2. Requisitos y ejecución

Se recomienda Ubuntu en una máquina virtual con instantánea previa, Bash y una cuenta autorizada para utilizar `sudo`. Para disponer de las herramientas adicionales:

```bash
sudo apt update
sudo apt install openssl ufw iproute2 iputils-ping dnsutils
```

Las opciones 6 y 7 de red requieren NetworkManager activo y una conexión gestionada por él. Compruébalo con `nmcli connection show`. Ubuntu Server puede utilizar otro gestor; instalar NetworkManager no garantiza que gestione las interfaces existentes. `resolvectl` es opcional en el código.

Desde la carpeta de los scripts, ejecutar el que corresponda:

```bash
bash 'administracion(2).sh'
bash 'contraseñas.sh'
bash permisos.sh
bash propietarios.sh
bash firewall.sh
bash red.sh
```

Alternativamente, `chmod +x archivo.sh` concede permiso de ejecución y `./archivo.sh` lo inicia. Las comillas protegen nombres con caracteres especiales, como los paréntesis. No es necesario ejecutar todo el script como root: las operaciones privilegiadas ya invocan `sudo`.

> **Precaución:** utilizar cuentas, archivos y conexiones de laboratorio. No modificar cuentas esenciales, permisos de `/`, ni reglas de acceso remoto sin disponer de una consola alternativa.

## 3. Fundamentos de Bash utilizados

| Elemento | Explicación |
|---|---|
| `#!/bin/bash` | Shebang: indica el intérprete cuando se ejecuta directamente el archivo. |
| `# comentario` | Texto explicativo que Bash no ejecuta. |
| `echo "texto"` | Imprime texto; `echo ""` añade una línea vacía. |
| `read -p "Pregunta" variable` | Muestra una pregunta y almacena la respuesta en una variable. |
| `variable=valor` | Asigna un valor sin espacios alrededor de `=`. |
| `"$variable"` | Expande el valor preservándolo como un argumento, incluso si contiene espacios. |
| `if [ "$opcion" == "1" ]; then` | Comprueba igualdad de cadenas y ejecuta la rama si se cumple. |
| `elif`, `else`, `fi` | Alternativas y cierre de la estructura condicional. |
| `&&`, `\|\|`, `!` | AND, OR y negación de una condición o estado de salida. |
| `[ -e "$ruta" ]` | Comprueba existencia de la ruta (un enlace simbólico roto no supera esta prueba). |
| `[ -d "$ruta" ]` | Comprueba si la ruta es un directorio. |
| `[ -n "$variable" ]` | Comprueba si la cadena no está vacía. |
| `for (( ; ; ))` | Bucle infinito sin inicialización, condición ni incremento. |
| `while true; do` | Bucle infinito utilizado en el gestor de contraseñas. |
| `for (( i=1; i<=num_usr; i++ ))` | Inicializa el contador, repite mientras no supere el límite y lo incrementa. |
| `do`, `done` | Delimitan el cuerpo de un bucle. |
| `break` | Sale del bucle más interno; en la opción de salida termina el menú. |
| `continue` | Salta el resto de la iteración y vuelve al menú. |
| `$(comando)` | Captura la salida estándar de un comando. |
| `\|` | Envía la salida estándar de un comando a la entrada del siguiente. |
| `&>/dev/null` | Descarta salida estándar y errores, conservando el estado de salida. |
| `> /dev/null` | Descarta únicamente la salida estándar. |
| `sudo` | Ejecuta un comando con privilegios elevados si la política lo permite. |
| `command -v programa` | Comprueba si Bash puede localizar un comando. |
| `\` al final de línea | Continúa el mismo comando en la línea siguiente. |

Todos los menús siguen el patrón mostrar opciones → leer `opcion` → seleccionar una rama → ejecutar comandos → volver al menú. Las confirmaciones suelen aceptar `s` o `S`; cualquier otra respuesta cancela la acción correspondiente. Un comando devuelve estado 0 si tiene éxito y normalmente un valor distinto de 0 si falla. Los scripts no comprueban sistemáticamente ese estado.

## 4. `administracion(2).sh`: usuarios y grupos

Los usuarios se identifican mediante UID y los grupos mediante GID. Cada usuario tiene un grupo principal y puede pertenecer a grupos suplementarios.

| Opción | Código principal | Funcionamiento |
|---|---|---|
| 1 | `sudo useradd -m "$nombre_usr"` | Lee `num_usr` y usa el contador `i` para solicitar y crear cada usuario. `-m` crea su directorio personal. No asigna contraseña explícitamente. |
| 2 | `sudo userdel -r "$nombre_usr"` o `sudo userdel "$nombre_usr"` | Lee `borrar_dir`; con s/S elimina la cuenta, su directorio personal y normalmente su buzón local. Sin `-r` conserva el directorio. No elimina necesariamente archivos del usuario en otras rutas. |
| 3 | `sudo groupadd "$nombre_grp"` | Lee `num_grp` y crea los grupos mediante un bucle contado. |
| 4 | `sudo usermod -aG "$nombre_grp" "$nombre_usr"` | `-G` indica grupos suplementarios y `-a` añade sin sustituir los anteriores. |
| 5 | `sudo gpasswd -d "$nombre_usr" "$nombre_grp"` | Elimina la pertenencia suplementaria al grupo indicado; no cambia el grupo principal. |
| 6 | `id "$nombre_usr"` | Consulta UID, GID principal y grupos del usuario. |
| 7 | `awk` sobre `/etc/passwd` y `/etc/group` | Lista nombres filtrados por UID/GID. |
| 8 | `break` | Termina el bucle principal. |

### Filtro de usuarios y grupos

```bash
awk -F':' '$3 >= 1000 && $3 != 65534 {print $1}' /etc/passwd
awk -F':' '$3 >= 1000 && $3 != 65534 {print $1}' /etc/group
```

`-F':'` establece los dos puntos como separador. `$3` es el UID en passwd y el GID en group; el filtro conserva valores mayores o iguales a 1000 excepto 65534. `{print $1}` imprime el nombre. Es un criterio aproximado de cuentas y grupos ordinarios, no un listado exhaustivo del sistema ni una consulta a servicios de identidad remotos. Las comillas simples impiden que Bash expanda los campos de awk.

Ejemplo: crear `alumno_prueba`, crear `proyecto_prueba`, añadir el usuario al grupo y consultar con `id alumno_prueba`. Una sesión ya iniciada puede necesitar reiniciarse para adquirir la nueva pertenencia.

## 5. `contraseñas.sh`: credenciales y caducidad

Este script utiliza `while true` y comprueba la existencia de las cuentas con `if id "$usuario" &>/dev/null; then` antes de las operaciones 2–7. Las contraseñas del sistema se gestionan mediante las herramientas de cuentas de Linux, no mediante edición directa de `/etc/shadow`.

| Opción | Código principal | Funcionamiento |
|---|---|---|
| 1 | `openssl rand -hex "$longitud"` / `openssl rand -base64 "$longitud"` | Lee `num_pass`, `formato` y `longitud` en bytes aleatorios. Genera tantas cadenas como indique el bucle. Formato 1 hexadecimal, 2 Base64; otro valor interrumpe el bucle de generación. |
| 2 | `sudo passwd "$usuario"` | Solicita y confirma interactivamente una nueva contraseña. |
| 3 | `sudo passwd -l "$usuario"` | Bloquea la autenticación por contraseña; no necesariamente otros métodos como claves SSH. |
| 4 | `sudo passwd -u "$usuario"` | Desbloquea la contraseña si el estado de la cuenta lo permite. |
| 5 | `sudo passwd -S "$usuario"` | Consulta el estado y datos de antigüedad de la contraseña. |
| 6 | `sudo chage -l "$usuario"` | Lista las políticas de caducidad. |
| 7a | `sudo chage -d 0 "$usuario"` | Establece la fecha del último cambio en cero para exigir cambio de contraseña en el siguiente acceso compatible. |
| 7b | `sudo chage -M "$dias" "$usuario"` | Configura la antigüedad máxima de la contraseña en días. |
| 8 | `break` | Sale del gestor. |

### Generación y estado de contraseñas

14 bytes aleatorios producen 28 caracteres hexadecimales o 20 caracteres Base64 (incluido relleno). El parámetro representa bytes de aleatoriedad, no caracteres de salida. Las cadenas se muestran en pantalla y no se asignan automáticamente a usuarios. No guardar contraseñas reales en capturas o repositorios.

`passwd -S` muestra normalmente nombre, estado (`P`: contraseña utilizable, `L`: bloqueada, `NP`: sin contraseña), fecha del último cambio, edad mínima, máxima, aviso e inactividad. `chage -l` presenta fechas y plazos de forma legible. La caducidad máxima se calcula desde el último cambio, no necesariamente desde el momento en que se ejecuta `chage -M`.

Ejemplo: seleccionar opción 1, generar 3 cadenas de 14 bytes en hexadecimal; después usar una cuenta de laboratorio para consultar su estado y fijar una validez máxima de 90 días.

## 6. `permisos.sh`: control de acceso

Los permisos tradicionales distinguen propietario (`u`), grupo (`g`) y otros (`o`). `r=4`, `w=2`, `x=1`. En archivos significan lectura, escritura y ejecución; en directorios, listar nombres, modificar entradas y atravesar el directorio, respectivamente (las operaciones pueden requerir combinaciones de permisos).

| Modo | Propietario | Grupo | Otros |
|---|---|---|---|
| 644 | rw- | r-- | r-- |
| 755 | rwx | r-x | r-x |
| 700 | rwx | --- | --- |
| 600 | rw- | --- | --- |

| Opción | Código principal | Funcionamiento |
|---|---|---|
| 1 | `ls -ld "$ruta"`, `ls -la "$ruta"` | Verifica existencia. `-l` formato detallado, `-d` muestra el directorio como objeto y `-a` incluye entradas ocultas. Si es directorio, permite listar su contenido. |
| 2 | `sudo chmod "$modo" "$ruta"` | Sustituye los permisos mediante modo octal. Si es directorio, `-R` permite aplicar el cambio recursivamente. Muestra permisos antes y después. |
| 3 | `sudo chmod "$simb" "$ruta"` | Aplica una expresión simbólica; ofrece la misma opción recursiva. |
| 4 | `sudo chown "$objetivo" "$ruta"` | Cambia usuario, grupo o ambos, según los valores introducidos en `prop` y `grp`. |
| 5a | `touch "$nuevo"`; `chmod "$modo" "$nuevo"` | Crea un archivo vacío si no existe; si existe, actualiza marcas temporales. Aplica los permisos sin sudo. |
| 5b | `mkdir -p "$nuevo"`; `chmod "$modo" "$nuevo"` | Crea un directorio y padres necesarios; aplica permisos a la ruta final, no a todos los padres. |
| 6 | `break` | Finaliza el menú. |

### Modo simbólico y propiedad

`u+x` añade ejecución al propietario; `g+w` añade escritura al grupo; `o-rwx` retira los tres permisos a otros; `a+r` añade lectura a todos. `+` añade, `-` retira y `=` establece los permisos de la clase indicada.

En la opción 4, `[ -n "$prop" ] && [ -n "$grp" ]` detecta si ambos campos están rellenos. Se construye `objetivo` como `usuario:grupo`, `usuario` o `:grupo`. Si ambos están vacíos, `continue` vuelve al menú. La opción no verifica previamente que existan usuario y grupo.

Ejemplo de prueba: crear `prueba.txt` con 644, añadir ejecución con `u+x` y consultar mediante `ls -ld prueba.txt`. El modo resultante será normalmente 744. No aplicar indiscriminadamente `chmod -R 644` a directorios: perderían el permiso de atravesarlos.

## 7. `propietarios.sh`: usuario y grupo propietarios

Complementa el gestor anterior con comprobaciones de existencia de usuarios y grupos. `ruta` identifica el objeto, `usuario` y `grupo` identifican los nuevos propietarios, y `rec` controla la recursividad.

| Opción | Código principal | Funcionamiento |
|---|---|---|
| 1 | `ls -ld "$ruta"` | Consulta propietario y grupo si existe la ruta. |
| 2 | `sudo chown "$usuario" "$ruta"` | Valida el usuario con `id` y cambia solo el propietario. |
| 3 | `sudo chgrp "$grupo" "$ruta"` | Valida el grupo con `getent group` y cambia solo el grupo propietario. |
| 4 | `sudo chown "$usuario:$grupo" "$ruta"` | Comprueba primero usuario y después grupo mediante condiciones negadas (`! id`, `! getent group`). Solo ejecuta el cambio si ambos existen. |
| 5 | `break` | Sale del menú. |

En las opciones 2–4 se comprueba si el objeto es directorio mediante `-d`. Si se confirma la recursividad, se añade `-R` al comando; de lo contrario solo se modifica la ruta indicada. `getent group` consulta la base de grupos configurada mediante NSS, no exclusivamente `/etc/group`.

Ejemplo: con el usuario `alumno_prueba` y el grupo `proyecto_prueba` creados, cambiar ambos propietarios de `prueba.txt` y verificar el resultado con `ls -ld prueba.txt`. Cambiar propietario no equivale a cambiar los bits de permisos, aunque puede alterar quién disfruta de ellos.

## 8. `firewall.sh`: administración de UFW

UFW es una interfaz de administración del firewall de Linux. Las reglas controlan tráfico de red; TCP y UDP son protocolos de transporte diferentes y un mismo número de puerto puede tener reglas distintas para cada uno.

| Opción | Código principal | Funcionamiento |
|---|---|---|
| 1 | `sudo ufw status verbose` | Muestra estado, políticas y reglas cuando corresponde. |
| 2a | `sudo ufw enable` | Activa el firewall previa confirmación. |
| 2b | `sudo ufw disable` | Desactiva el firewall previa confirmación. |
| 3 | `sudo ufw default deny incoming`; `sudo ufw default allow outgoing` | Fija denegación entrante y permiso saliente como políticas por defecto; no elimina reglas específicas existentes. |
| 4 | `sudo ufw allow "$puerto/$protocolo"` o `sudo ufw deny "$puerto/$protocolo"` | Lee `accion_puerto`, `num_puertos` y, en cada iteración, `puerto` y `protocolo`. Solicita confirmación individual. |
| 5 | `sudo ufw allow from "$ip_origen"` | Permite tráfico entrante desde el origen indicado, sin limitar puerto o protocolo en la regla. |
| 6 | `sudo ufw reload` | Recarga las reglas previa confirmación. |
| 7 | `break` | Sale del gestor. |

Las variables `accion_ufw`, `accion_puerto` y `confirmar` controlan las ramas. Las acciones a/A y b/B se aceptan mediante OR. Una acción de puerto incorrecta provoca `break` en el bucle interno, no la salida del programa.

Ejemplo: permitir 8080/tcp mediante opción 4, consultar opción 1 y comprobar desde otra máquina de laboratorio con un servicio realmente escuchando en ese puerto. Permitir un puerto no inicia ningún servicio. Las reglas previas y su orden pueden afectar el resultado; añadir una denegación no garantiza anular una autorización anterior. El script no incluye una opción para eliminar reglas.

**Advertencia:** activar UFW puede interrumpir SSH si no existe una regla adecuada. La opción 5 es amplia; usar únicamente direcciones de confianza en el laboratorio.

## 9. `red.sh`: configuración y diagnóstico de red

Una interfaz conecta el sistema a una red. Una dirección IPv4 con prefijo CIDR (por ejemplo `/24`) indica la dirección y longitud de la parte de red. El gateway permite alcanzar otras redes; DNS traduce nombres a direcciones; DHCP permite obtener configuración automáticamente.

### Opción 1 — Consultar interfaces

```bash
ip -brief -4 addr show
ip route show default
```

`-brief` resume la salida, `-4` limita a IPv4 y `addr show` lista direcciones. El segundo comando muestra rutas predeterminadas, normalmente con gateway e interfaz.

### Opción 2 — Dirección IPv4 secundaria

```bash
sudo ip addr add "$ip_extra" dev "$interfaz"
sudo ip addr del "$ip_extra" dev "$interfaz"
ip -brief -4 addr show dev "$interfaz"
```

`sub_ip` selecciona añadir o eliminar, `interfaz` contiene el nombre del dispositivo e `ip_extra` contiene dirección y prefijo. `dev` selecciona la interfaz. Son cambios en la configuración activa, normalmente no persistentes tras reinicio o reactivación del perfil. El código no comprueba que la dirección esté libre, sea secundaria o pertenezca a la misma subred; el operador debe comprobarlo. No eliminar la dirección principal.

### Opción 3 — Conectividad

```bash
gateway=$(ip route show default | awk '/default/ {print $3}' | head -n 1)
ping -c 3 127.0.0.1
ping -c 3 "$gateway"
ping -c 3 8.8.8.8
```

La sustitución de comandos guarda en `gateway` el tercer campo de la primera ruta predeterminada que coincide con `default`. Funciona para rutas habituales con formato `default via IP ...`; no contempla todas las topologías. `head -n 1` selecciona la primera línea. El ping al gateway solo se realiza si la variable no está vacía. `-c 3` envía tres solicitudes ICMP. Loopback comprueba la comunicación local, gateway la conectividad hacia el router y 8.8.8.8 la conectividad IP externa. Un ping fallido no demuestra por sí solo que el destino esté caído: ICMP puede estar filtrado.

### Opción 4 — Resolución local

```bash
sudo sed -i '/servidor-empresa/d' /etc/hosts
echo "$ip_srv servidor-empresa" | sudo tee -a /etc/hosts > /dev/null
getent hosts servidor-empresa
ping -c 2 servidor-empresa
```

`ip_srv` almacena la dirección introducida. `sed -i` modifica el archivo directamente; la expresión elimina cualquier línea que contenga `servidor-empresa`, incluso comentarios o alias coincidentes. `tee -a` añade la nueva entrada con privilegios, sin sobrescribir el archivo completo; se oculta su salida estándar. `getent hosts` consulta la resolución configurada en el sistema y `ping` prueba el nombre. No se crea un servidor DNS: la asociación es local a la máquina. Conviene guardar una copia de `/etc/hosts` antes de utilizar esta opción.

### Opción 5 — DNS

```bash
resolvectl status | grep -E "Link|DNS Servers"
grep "^nameserver" /etc/resolv.conf
dig +short "$dominio"
nslookup "$dominio"
```

El script comprueba con `command -v` si existe `resolvectl`; si existe, filtra líneas que contienen `Link` o `DNS Servers` mediante expresiones regulares extendidas (`-E`). Si no, consulta las líneas que empiezan por `nameserver` en `/etc/resolv.conf` (`^` indica inicio de línea). Estas pueden apuntar a un resolvedor local, no directamente al DNS ascendente. Después lee `dominio`: usa `dig +short` si está disponible y, en caso contrario, `nslookup`. Ambos consultan DNS; no equivalen a consultar `/etc/hosts`. El filtro de resolvectl puede omitir información relevante.

### Opción 6 — Configuración estática

```bash
nmcli connection show
conexion=${conexion:-"Conexion cableada 1"}
sudo nmcli connection modify "$conexion" \
    ipv4.addresses "$ip_estatica" \
    ipv4.gateway "$gw_estatico" \
    ipv4.dns "$dns_estatico" \
    ipv4.method manual
sudo nmcli connection up "$conexion"
```

`nmcli connection show` lista perfiles de NetworkManager, que no son necesariamente iguales al nombre de interfaz. `${conexion:-"Conexion cableada 1"}` utiliza ese valor por defecto si la respuesta está vacía; el perfil debe existir con ese nombre exacto. `ip_estatica` contiene dirección/prefijo, `gw_estatico` el gateway y `dns_estatico` los servidores DNS. `connection modify` modifica el perfil de forma persistente y `ipv4.method manual` selecciona configuración manual. `connection up` reactiva el perfil para aplicar los cambios. La acción exige confirmación.

### Opción 7 — Restaurar DHCP

```bash
sudo nmcli connection modify "$conexion" \
    ipv4.method auto \
    ipv4.addresses "" \
    ipv4.gateway "" \
    ipv4.dns ""
sudo nmcli connection up "$conexion"
nmcli -f ipv4.method,IP4.ADDRESS,IP4.GATEWAY,IP4.DNS connection show "$conexion"
```

Tras elegir y confirmar el perfil, `auto` activa configuración IPv4 automática y las cadenas vacías eliminan las direcciones, gateway y DNS manuales indicados. `-f` selecciona campos para comprobar el método y la configuración IP activa. No restaura necesariamente todas las propiedades originales del perfil (por ejemplo, opciones DNS adicionales o rutas manuales preexistentes). Requiere un servidor DHCP accesible para obtener una concesión normal.

### Opción 8 — Salida

`break` termina el bucle principal. Una opción desconocida muestra el mensaje de error y vuelve al menú.

Ejemplo: en una VM, consultar interfaz y gateway, añadir una IP secundaria libre de la misma subred, verificarla y eliminarla. Para probar IP estática y DHCP, utilizar los valores reales de la red de laboratorio, no copiar automáticamente las direcciones de ejemplo del menú. Realizar estas operaciones desde la consola de VirtualBox para evitar perder acceso remoto.

## 10. Prueba integrada recomendada

| Paso | Script | Evidencia esperada |
|---|---|---|
| 1 | Administración | Crear usuario y grupo de prueba; comprobar con `id`. |
| 2 | Contraseñas | Asignar contraseña, consultar estado y configurar caducidad. |
| 3 | Permisos | Crear archivo de laboratorio y modificar modo octal y simbólico. |
| 4 | Propietarios | Asignar usuario y grupo de prueba y verificar con `ls -ld`. |
| 5 | Firewall | Consultar políticas, configurar una regla de laboratorio y verificar. |
| 6 | Red | Consultar interfaces, probar conectividad y resolución; añadir y retirar una IP secundaria. |

## 11. Limitaciones del código original y posibles mejoras

- Los mensajes de éxito de varias ramas se imprimen sin comprobar el resultado del comando anterior. Un mensaje no constituye evidencia de éxito.
- No existe validación sistemática de cantidades, puertos, protocolos, modos octales, IP, prefijos o nombres. Se delegan muchas comprobaciones en los comandos del sistema.
- `read -p` no utiliza `-r`, por lo que las barras inversas pueden interpretarse como escapes. Tampoco se gestiona explícitamente el fin de entrada.
- Las operaciones recursivas y la eliminación de usuarios pueden tener consecuencias irreversibles. No existe un mecanismo de reversión automático.
- Los scripts no implementan registro centralizado de operaciones ni control de acceso propio; dependen de permisos y sudo.
- El gestor de permisos y el de propietarios comparten funcionalidad; el segundo incorpora comprobaciones adicionales de usuario y grupo.
- Las configuraciones de red y firewall dependen del entorno. No hay detección automática de todos los posibles gestores de red ni recuperación de conectividad.

Como mejora futura, comprobar el estado de salida con `if comando; then ... else ... fi`, validar entradas antes de ejecutar cambios, utilizar `read -r`, añadir confirmaciones en operaciones destructivas y documentar procedimientos de reversión.

## 12. Verificación y referencias locales

Se ha comprobado la sintaxis de los seis scripts con `bash -n`; todos superan esta comprobación. No se han ejecutado las operaciones administrativas sobre Ubuntu durante la documentación. La comprobación sintáctica no garantiza el funcionamiento de los comandos ni la validez de sus entradas.

Para repetir la comprobación:

```bash
bash -n 'administracion(2).sh'
bash -n 'contraseñas.sh'
bash -n permisos.sh
bash -n propietarios.sh
bash -n firewall.sh
bash -n red.sh
```

Para ampliar información en Ubuntu: `man bash`, `man useradd`, `man userdel`, `man usermod`, `man groupadd`, `man gpasswd`, `man id`, `man awk`, `man passwd`, `man chage`, `man openssl-rand`, `man chmod`, `man chown`, `man chgrp`, `man ufw`, `man ip-address`, `man ip-route`, `man nmcli`, `man sed`, `man getent`, `man resolvectl` y `man dig`.

Esta documentación describe los seis archivos entregados sin modificar su código fuente.
