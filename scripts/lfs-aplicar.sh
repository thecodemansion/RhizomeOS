#!/bin/bash
# Aplica cambios al LFS ya terminado: monta el disco, hace en orden lo que se le pase y lo desmonta.
# Cada argumento puede ser:
#   - un paquete de BLFS (su id en scripts/blfs/libro/indice.tsv, p. ej. «curl», o en el de las recetas
#     propias, scripts/blfs/propios/indice.tsv): lo construye scripts/blfs-paquete.sh. Con «@N» detrás
#     (gdk-pixbuf@2), es la N-ésima vez que se construye ese paquete: cuando el libro pide reconstruirlo
#     después de otro;
#   - un script (p. ej. scripts/blfs/01-bash-inicio.sh): se ejecuta DENTRO (chroot), como root;
#   - NOMBRE=valor: una variable para los scripts que vienen detrás. Con NOMBRE=@archivo, el valor es
#     el contenido de ese archivo del anfitrión (como en curl). Así los datos personales (un nombre de
#     usuario, una clave pública) se pasan al ejecutar y no se escriben en el repositorio.
#     REHACER=id,id (p. ej. REHACER=vte,thunar@2): esos paquetes se construyen aunque estén marcados como
#     hechos (lo mira blfs-paquete.sh). Para cuando la marca miente: un fallo que pasó por bueno.
# Cada paso deja su log en logs/blfs/ y una línea en logs/progreso.tsv.
# El disco tiene que estar enganchado a WSL, así que la máquina virtual tiene que estar apagada:
# lo más cómodo es scripts\lfs-aplicar.ps1, que lo hace todo con un solo permiso de administrador.
# Uso (como root en WSL): lfs-aplicar.sh curl wget scripts/blfs/02-perfil-d.sh [...]
set -euo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)
[ $# -gt 0 ] || { echo "Uso: lfs-aplicar.sh <paquete BLFS | scripts/blfs/NN-algo.sh | NOMBRE=valor> [...]"; exit 1; }
mkdir -p "$AQUI/logs/blfs"
ENTORNO=()

mountpoint -q $LFS || bash "$AQUI/scripts/lfs-disco.sh"
mountpoint -q $LFS/dev     || mount --bind /dev $LFS/dev
mountpoint -q $LFS/dev/pts || mount -t devpts devpts -o gid=5,mode=0620 $LFS/dev/pts
mountpoint -q $LFS/proc    || mount -t proc proc $LFS/proc
mountpoint -q $LFS/sys     || mount -t sysfs sysfs $LFS/sys
mountpoint -q $LFS/run     || mount -t tmpfs tmpfs $LFS/run
if [ -h $LFS/dev/shm ]; then install -d -m 1777 $LFS$(realpath /dev/shm)
else mountpoint -q $LFS/dev/shm || mount -t tmpfs -o nosuid,nodev tmpfs $LFS/dev/shm; fi
# DNS dentro del chroot: el /etc/resolv.conf del LFS apunta a /run/systemd/resolve/stub-resolv.conf
# (capítulo 9), que en el sistema arrancado escribe systemd-resolved. Aquí /run es un tmpfs vacío,
# así que se le pone el del anfitrión; desaparece al desmontar.
mkdir -p $LFS/run/systemd/resolve
cp -L /etc/resolv.conf $LFS/run/systemd/resolve/stub-resolv.conf
echo "== Espacio en el disco del LFS: $(df -h --output=used,avail,pcent $LFS | tail -1 | awk '{print $1 " usados, " $2 " libres (" $3 ")"}')"

for a in "$@"; do
    if [[ $a =~ ^[A-Z_][A-Z0-9_]*= ]]; then
        nombre=${a%%=*}; valor=${a#*=}
        if [[ $valor == @* ]]; then valor=$(< "${valor#@}"); fi
        ENTORNO+=("$nombre=$valor")
        echo "== variable $nombre para los scripts siguientes"
        continue
    fi
    case $a in /*) f=$a ;; *) f=$AQUI/$a ;; esac
    if [ -f "$f" ]; then
        tipo=script; nom=$(basename "$f" .sh)
    elif awk -F'\t' -v id="${a%@*}" '$1 == id {e=1} END {exit !e}' "$AQUI"/scripts/blfs/{libro,propios}/indice.tsv; then
        tipo=paquete; nom=$a
    else
        echo "«$a» no es un script ni un paquete de scripts/blfs/{libro,propios}/indice.tsv"; umount -R $LFS; exit 1
    fi
    log=$AQUI/logs/blfs/$nom.log
    ini=$(date +%s)
    echo "== $(date '+%F %T') $nom ($tipo)" | tee -a "$log"
    if [ $tipo = paquete ]; then
        if env "${ENTORNO[@]}" bash "$AQUI/scripts/blfs-paquete.sh" "$a" 2>&1 | tee -a "$log"; then estado=OK; else estado=FALLO; fi
    else
        if chroot "$LFS" /usr/bin/env -i HOME=/root TERM=xterm PATH=/usr/bin:/usr/sbin "${ENTORNO[@]}" \
               /bin/bash -euo pipefail < "$f" 2>&1 | tee -a "$log"; then estado=OK; else estado=FALLO; fi
    fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" BLFS "$nom" "$estado" \
        "$(( $(date +%s) - ini ))" >> "$AQUI/logs/progreso.tsv"
    echo "== $nom: $estado"
    if [ $estado != OK ]; then
        echo "----- últimas líneas de logs/blfs/$nom.log -----"; tail -30 "$log"
        umount -R $LFS; exit 1
    fi
done

umount -R $LFS
echo "Disco desmontado"
