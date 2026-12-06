#!/bin/bash
# Aplica cambios al LFS ya terminado: monta el disco, ejecuta DENTRO (chroot) los scripts que se le pasen,
# en orden, y lo desmonta. Cada script deja su log en logs/blfs/.
# El disco tiene que estar enganchado a WSL, así que la máquina virtual tiene que estar apagada:
# lo más cómodo es scripts\lfs-aplicar.ps1, que lo hace todo con un solo permiso de administrador.
# Uso (como root en WSL): lfs-aplicar.sh scripts/blfs/01-bash-inicio.sh [más scripts...]
set -euo pipefail
export LFS=/mnt/lfs
AQUI=$(cd "$(dirname "$0")/.." && pwd)
[ $# -gt 0 ] || { echo "Uso: lfs-aplicar.sh scripts/blfs/NN-algo.sh [...]"; exit 1; }
mkdir -p "$AQUI/logs/blfs"

mountpoint -q $LFS || bash "$AQUI/scripts/lfs-disco.sh"
mountpoint -q $LFS/dev     || mount --bind /dev $LFS/dev
mountpoint -q $LFS/dev/pts || mount -t devpts devpts -o gid=5,mode=0620 $LFS/dev/pts
mountpoint -q $LFS/proc    || mount -t proc proc $LFS/proc
mountpoint -q $LFS/sys     || mount -t sysfs sysfs $LFS/sys
mountpoint -q $LFS/run     || mount -t tmpfs tmpfs $LFS/run

for s in "$@"; do
    case $s in /*) f=$s ;; *) f=$AQUI/$s ;; esac
    [ -r "$f" ] || { echo "No encuentro $s"; exit 1; }
    log=$AQUI/logs/blfs/$(basename "$f" .sh).log
    ini=$(date +%s)
    echo "== $(date '+%F %T') $(basename "$f")" | tee -a "$log"
    if chroot "$LFS" /usr/bin/env -i HOME=/root TERM=xterm PATH=/usr/bin:/usr/sbin \
           /bin/bash -euo pipefail < "$f" 2>&1 | tee -a "$log"; then estado=OK; else estado=FALLO; fi
    printf '%s\t%s\t%s\t%s\t%s\n' "$(date '+%F %T')" BLFS "$(basename "$f" .sh)" "$estado" \
        "$(( $(date +%s) - ini ))" >> "$AQUI/logs/progreso.tsv"
    echo "== $(basename "$f"): $estado"
    [ $estado = OK ] || { umount -R $LFS; exit 1; }
done

umount -R $LFS
echo "Disco desmontado"
