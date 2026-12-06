#!/bin/bash
# Monta el disco del LFS en /mnt/lfs (se ejecuta como root dentro de Ubuntu-24.04).
# Libro: secciones 2.4 (partición), 2.5 (sistema de archivos), 2.6 ($LFS) y 2.7 (montaje).
#
# El disco es el VHDX de 40 GiB que montar-disco.ps1 engancha a WSL.
#  - Si tiene la partición con etiqueta LFS: solo la monta.
#  - Si está completamente vacío (sin firma alguna): crea la tabla MBR, una partición
#    ext4 arrancable con etiqueta LFS, y la monta.
#  - Cualquier otra cosa: se para sin tocar nada (para no borrar nunca un disco ajeno).
set -euo pipefail
export LFS=/mnt/lfs
TAM=$((40 * 1024 * 1024 * 1024))   # 40 GiB exactos, lo que crea diskpart con maximum=40960

if mountpoint -q "$LFS"; then
    echo "Ya montado: $(findmnt -no SOURCE "$LFS") en $LFS"; df -h "$LFS" | tail -1; exit 0
fi

# ¿Ya existe la partición LFS? (blkid lee el disco, no depende de udev)
PART=$(blkid -t LABEL=LFS -o device 2>/dev/null | head -1 || true)

if [ -z "$PART" ]; then
    mapfile -t DISCOS < <(lsblk -dbno NAME,SIZE,TYPE | awk -v t="$TAM" '$2==t && $3=="disk"{print "/dev/"$1}')
    if [ "${#DISCOS[@]}" -ne 1 ]; then
        echo "ERROR: esperaba un único disco de 40 GiB y hay ${#DISCOS[@]}: ${DISCOS[*]:-ninguno}"; lsblk -o NAME,SIZE,TYPE,LABEL,MOUNTPOINTS; exit 1
    fi
    D=${DISCOS[0]}
    if [ -n "$(wipefs -n "$D")" ] || [ -n "$(lsblk -no NAME "$D" | tail -n +2)" ]; then
        echo "ERROR: $D tiene datos o particiones y no lleva la etiqueta LFS. No lo toco."; wipefs -n "$D"; exit 1
    fi
    echo ">> Disco nuevo y vacío: $D. Particiono (MBR, una partición Linux arrancable)."
    printf 'label: dos\n,,L,*\n' | sfdisk "$D"
    partprobe "$D" 2>/dev/null || blockdev --rereadpt "$D" || true
    sleep 1
    PART=${D}1
    [ -b "$PART" ] || { echo "ERROR: no aparece $PART"; exit 1; }
    mkfs.ext4 -L LFS "$PART"
fi

mkdir -pv "$LFS"
mount -v -t ext4 "$PART" "$LFS"
chown root:root "$LFS"
chmod 755 "$LFS"
df -h "$LFS" | tail -1
